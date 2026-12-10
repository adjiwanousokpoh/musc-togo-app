import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _matchs = true;
  bool _events = true;
  bool _annonces = true;
  bool _cotisation = true;
  bool _anniversaires = false;

  @override
  Widget build(BuildContext context) {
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
                _PermissionBanner(),
                const SizedBox(height: 16),
                const Text(
                  'Me prevenir pour',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _NotifToggle(
                  title: 'Matchs et projections',
                  subtitle: "Rappel 1 h avant le coup d'envoi.",
                  value: _matchs,
                  onChanged: (v) => setState(() => _matchs = v),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Mes evenements',
                  subtitle: "Rappel la veille et 1 h avant ; changement d'heure ou de lieu.",
                  value: _events,
                  onChanged: (v) => setState(() => _events = v),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Annonces du bureau',
                  subtitle: 'Nouvelles annonces importantes.',
                  value: _annonces,
                  onChanged: (v) => setState(() => _annonces = v),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Ma cotisation',
                  subtitle: "7 jours avant l'echeance, puis en cas de retard.",
                  value: _cotisation,
                  onChanged: (v) => setState(() => _cotisation = v),
                ),
                const SizedBox(height: 8),
                _NotifToggle(
                  title: 'Anniversaires du jour',
                  subtitle: 'Un rappel le matin quand un membre fete son anniversaire.',
                  value: _anniversaires,
                  onChanged: (v) => setState(() => _anniversaires = v),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Les messages sur ta demande d'adhesion et ton compte arrivent toujours.",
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
                  'Les notifications sont desactivees sur ce telephone.',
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
              onTap: () {},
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
