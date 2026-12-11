import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../notifications/application/notification_host.dart';
import '../../notifications/domain/app_notification.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

final _preferencesProvider = StreamProvider.autoDispose<NotificationPreferences>(
  (ref) => ref.watch(notificationRepositoryProvider).watchPreferences(),
);

/// Réglages « Me prévenir pour » (maquette ProfilNotifs), enregistrés sur le
/// serveur : c'est lui qui décide d'envoyer ou non chaque notification.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with WidgetsBindingObserver {
  NotificationPreferences? _local;
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPermission();
  }

  Future<void> _checkPermission() async {
    final enabled = await ref.read(pushServiceProvider).areEnabled();
    if (mounted) setState(() => _enabled = enabled);
  }

  Future<void> _activate() async {
    final enabled = await ref.read(pushServiceProvider).requestPermission();
    if (!mounted) return;
    setState(() => _enabled = enabled);
    if (!enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Active les notifications de MUSC TOGO dans les réglages du téléphone.'),
        ),
      );
    }
  }

  Future<void> _update(NotificationPreferences current, NotificationPreferences next) async {
    setState(() => _local = next);
    try {
      await ref.read(notificationRepositoryProvider).savePreferences(next);
    } catch (_) {
      if (!mounted) return;
      setState(() => _local = current);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text("Réglage non enregistré. Vérifie ta connexion et réessaie."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final server = ref.watch(_preferencesProvider).value;
    final prefs = _local ?? server ?? const NotificationPreferences();
    void set(NotificationPreferences next) => _update(prefs, next);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(onBack: () => context.pop()),
                const SizedBox(height: 24),
                if (_enabled == false) ...[
                  _PermissionBanner(onActivate: _activate),
                  const SizedBox(height: 16),
                ],
                const Text(
                  'Me prévenir pour',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _NotifToggle(
                  title: 'Matchs et projections',
                  subtitle: "Rappel 1 h avant le coup d'envoi.",
                  value: prefs.matches,
                  onChanged: (v) => set(prefs.copyWith(matches: v)),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Mes événements',
                  subtitle: "Rappel la veille et 1 h avant ; changement d'heure ou de lieu.",
                  value: prefs.events,
                  onChanged: (v) => set(prefs.copyWith(events: v)),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Annonces du bureau',
                  subtitle: 'Nouvelles annonces importantes.',
                  value: prefs.announcements,
                  onChanged: (v) => set(prefs.copyWith(announcements: v)),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Ma cotisation',
                  subtitle: "7 jours avant l'échéance, puis en cas de retard.",
                  value: prefs.dues,
                  onChanged: (v) => set(prefs.copyWith(dues: v)),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Anniversaires du jour',
                  subtitle: 'Un rappel le matin quand un membre fête son anniversaire.',
                  value: prefs.birthdays,
                  onChanged: (v) => set(prefs.copyWith(birthdays: v)),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Les messages sur ta demande d'adhésion et ton compte arrivent toujours.",
                  style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Retour',
          child: Material(
            color: MuscColors.black,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox.square(
                dimension: 48,
                child: Icon(Icons.arrow_back_rounded, color: MuscColors.yellow, size: 22),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Notifications',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({required this.onActivate});
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MuscColors.yellow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, size: 24, color: Colors.black),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Les notifications sont désactivées sur ce téléphone.',
                  style: TextStyle(fontSize: 16, height: 1.4, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: MuscColors.black,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onActivate,
              child: const SizedBox(
                height: 48,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      'Activer',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifToggle extends StatelessWidget {
  const _NotifToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF555555)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        height: 32,
        padding: const EdgeInsets.all(4),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? MuscColors.yellow : const Color(0xFFBDBDBD),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: value ? MuscColors.black : Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
