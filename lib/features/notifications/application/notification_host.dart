import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

const _promptSeenKey = 'notifications.prompt_seen';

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
    if (_location == Routes.home) _maybeAskPermission();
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
    if (prefs.getBool(_promptSeenKey) ?? false) return;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted || await _push.areEnabled()) {
      await prefs.setBool(_promptSeenKey, true);
      return;
    }
    await prefs.setBool(_promptSeenKey, true);
    final navigatorContext = _router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null || !navigatorContext.mounted) {
      await prefs.remove(_promptSeenKey);
      _promptChecked = false;
      return;
    }
    final accept = await showNotificationPermissionSheet(navigatorContext);
    if (accept == true) await _push.requestPermission();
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

//// Écran « Reste au courant de tout » (maquette validée NotifAutorisation) :
/// plein écran rouge, demandé une seule fois. Renvoie true pour « Activer ».
Future<bool?> showNotificationPermissionSheet(BuildContext context) =>
    Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const _NotificationPermissionScreen()));

class _NotificationPermissionScreen extends StatelessWidget {
  const _NotificationPermissionScreen();

  static const _red = Color(0xFF9B1117);

  @override
  Widget build(BuildContext context) {
    Widget point(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.check_rounded, size: 20, color: MuscColors.yellow),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, color: Colors.white, fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _red,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 80),
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: MuscColors.yellow.withValues(alpha: 0.35), spreadRadius: 8)],
                        ),
                        child: const Icon(Icons.notifications_none_rounded, size: 44, color: MuscColors.yellow),
                      ),
                      const SizedBox(height: 40),
                      Semantics(
                        header: true,
                        child: const Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Reste au courant\n',
                                style: TextStyle(fontWeight: FontWeight.w300),
                              ),
                              TextSpan(
                                text: 'de tout',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 32,
                            height: 1.15,
                            letterSpacing: -0.5,
                            color: Colors.white,
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Active les notifications pour savoir quand ta demande est acceptée et ne rater aucun match.',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.white.withValues(alpha: 0.88),
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                      const SizedBox(height: 24),
                      point('Réponse du bureau à ta demande'),
                      point('Rappel avant chaque match et événement'),
                      point('Annonces importantes du club'),
                      const Spacer(),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MuscColors.yellow,
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: const Text('Activer les notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          child: const Text(
                            'Plus tard',
                            style: TextStyle(fontSize: 16, decoration: TextDecoration.underline, decorationColor: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
