import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/router.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/storage/preferences.dart';
import '../domain/app_notification.dart';
import '../presentation/notification_center_screen.dart';
import 'push_service.dart';

final pushServiceProvider = Provider<PushService>((ref) => PushService());

/// Nombre de demandes déjà faites (0, 1 ou 2) et date du « Plus tard ».
const _promptCountKey = 'notifications.prompt_count';
const _promptLaterKey = 'notifications.prompt_later_at';

/// Se déconnecter en retirant d'abord ce téléphone des envois push.
Future<void> signOutAndForgetDevice(WidgetRef ref) async {
  final token = ref.read(pushServiceProvider).token;
  if (token != null) {
    try {
      await ref.read(notificationRepositoryProvider).unregisterDeviceToken(token);
    } catch (_) {
      // Sans connexion : le serveur retirera le jeton quand FCM le refusera.
    }
  }
  await ref.read(authRepositoryProvider).signOut();
}

/// Relie les notifications du serveur au téléphone, pour toute l'app :
/// - une notification qui arrive en direct s'affiche dans la barre système ;
/// - le jeton push de ce téléphone est enregistré pour la personne connectée ;
/// - toucher une notification ouvre l'écran lié ;
/// - une seule fois, on propose d'activer les notifications (maquette
///   NotifAutorisation).
class NotificationHost extends ConsumerStatefulWidget {
  const NotificationHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<NotificationHost> createState() => _NotificationHostState();
}

class _NotificationHostState extends ConsumerState<NotificationHost> with WidgetsBindingObserver {
  final _seen = <String>{};
  bool _primed = false;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  String? _registeredFor;
  String? _registeredToken;
  String? _pendingLink;
  bool _promptChecked = false;
  StreamSubscription<String>? _tokenSub;
  late final PushService _push = ref.read(pushServiceProvider);
  late final GoRouter _router = ref.read(routerProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router.routerDelegate.addListener(_onRouteChanged);
    _tokenSub = _push.tokens.listen((_) => _syncToken());
    unawaited(
      _push.init(onOpen: _openLink).then((_) {
        final pending = _push.takePendingLink();
        if (pending != null) _openLink(pending);
        _syncToken();
      }),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.routerDelegate.removeListener(_onRouteChanged);
    _tokenSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _lifecycle = state;

  String get _location {
    try {
      return _router.routerDelegate.currentConfiguration.uri.path;
    } catch (_) {
      return Routes.splash;
    }
  }

  /// L'app est-elle prête à ouvrir un lien (connecté, après l'accueil) ?
  bool get _inApp {
    final location = _location;
    final signedIn = ref.read(currentUserProvider).value != null;
    const outside = [Routes.splash, Routes.onboarding, Routes.welcome, Routes.signUp, Routes.signIn];
    return signedIn && !outside.any((p) => location == p || (p != Routes.splash && location.startsWith('$p/')));
  }

  void _openLink(String link) {
    if (!_inApp) {
      _pendingLink = link;
      return;
    }
    _router.push(link);
  }

  void _onRouteChanged() {
    if (!_inApp) return;
    final pending = _pendingLink;
    if (pending != null) {
      _pendingLink = null;
      scheduleMicrotask(() => _router.push(pending));
    }
    // Après la création du compte (accueil membre ou profil en attente),
    // jamais au tout premier lancement.
    if (_location == Routes.home || _location == Routes.myProfile) _maybeAskPermission();
  }

  Future<void> _syncToken() async {
    final uid = ref.read(currentUserProvider).value?.uid;
    final token = _push.token;
    if (uid == null || token == null) return;
    if (_registeredFor == uid && _registeredToken == token) return;
    try {
      await ref
          .read(notificationRepositoryProvider)
          .registerDeviceToken(token, platform: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
      _registeredFor = uid;
      _registeredToken = token;
    } catch (error) {
      debugPrint('Enregistrement du jeton push : $error');
    }
  }

  void _onNotifications(List<AppNotification> list) {
    if (!_primed) {
      // Première lecture : tout ce qui existe déjà est dans le centre, on
      // n'affiche rien dans la barre système.
      _seen.addAll(list.map((n) => n.id));
      _primed = true;
      return;
    }
    final fresh = [
      for (final n in list)
        if (_seen.add(n.id) && !n.read) n,
    ];
    // App en arrière-plan avec le push actif : Firebase l'affiche déjà.
    final pushHandles = _lifecycle != AppLifecycleState.resumed && _push.hasPush && _registeredToken != null;
    if (pushHandles) return;
    for (final n in fresh.reversed) {
      unawaited(_push.show(n));
    }
  }

  Future<void> _maybeAskPermission() async {
    if (_promptChecked) return;
    _promptChecked = true;
    final prefs = ref.read(sharedPreferencesProvider);
    final count = prefs.getInt(_promptCountKey) ?? 0;
    if (count >= 2) return;
    if (count == 1) {
      // « Plus tard » : une seule autre demande, au moins un jour après.
      final later = prefs.getInt(_promptLaterKey) ?? 0;
      if (DateTime.now().millisecondsSinceEpoch - later < const Duration(days: 1).inMilliseconds) return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (await _push.areEnabled()) {
      await prefs.setInt(_promptCountKey, 2);
      return;
    }
    final navigatorContext = _router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null || !navigatorContext.mounted) {
      _promptChecked = false;
      return;
    }
    final accept = await showNotificationPermissionSheet(navigatorContext);
    if (accept == true) {
      await prefs.setInt(_promptCountKey, 2);
      await _push.requestPermission();
    } else {
      await prefs.setInt(_promptCountKey, count + 1);
      await prefs.setInt(_promptLaterKey, DateTime.now().millisecondsSinceEpoch);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider.select((u) => u.value?.uid), (previous, uid) {
      if (previous == uid) return;
      _seen.clear();
      _primed = false;
      _registeredFor = null;
      _registeredToken = null;
      if (uid != null) _syncToken();
    });
    ref.listen<AsyncValue<List<AppNotification>>>(notificationsProvider, (_, next) {
      final list = next.value;
      if (list != null) _onNotifications(list);
    });
    return widget.child;
  }
}

//// Feuille « Reste au courant de tout » (maquette NotifAutorisation validée
/// le 12 déc.) : coins 36, marges 12, au-dessus de la zone système.
Future<bool?> showNotificationPermissionSheet(BuildContext context) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (sheet) {
    final bottom = MediaQuery.of(sheet).viewPadding.bottom;
    Widget point(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check_rounded, size: 20, color: MuscColors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, bottom + 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(36),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 10))],
        ),
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: Color(0xFFFDECEC), shape: BoxShape.circle),
                child: const Icon(Icons.notifications_active_outlined, size: 36, color: Color(0xFF9B1117)),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: const Text(
                'Reste au courant de tout',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Active les notifications pour savoir quand ta demande est acceptée et ne rater aucun match.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 20),
            point('Réponse du bureau à ta demande'),
            point('Rappel avant chaque match et événement'),
            point('Annonces importantes du club'),
            const SizedBox(height: 16),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(sheet, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text('Activer les notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.pop(sheet, false),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF111111)),
                child: const Text('Plus tard', style: TextStyle(fontSize: 16, decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
