import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../auth/presentation/auth_widgets.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }

    Future<void> toggle(String field, bool value) async {
      final uid = ref.read(currentUidProvider).value!;
      try {
        switch (field) {
          case 'birth':
            await ref.read(userRepositoryProvider).updateProfile(uid, birthDateVisible: value);
          case 'sex':
            await ref.read(userRepositoryProvider).updateProfile(uid, sexVisible: value);
          case 'profession':
            await ref.read(userRepositoryProvider).updateProfile(uid, professionVisible: value);
          case 'whatsapp':
            await ref.read(userRepositoryProvider).updateProfile(uid, whatsappVisible: value);
        }
      } catch (e) {
        if (context.mounted) showMuscSnack(context, 'Erreur : $e');
      }
    }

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
                const Text(
                  'Ce que les membres voient de toi',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  title: 'Mon anniversaire',
                  subtitle: "Ton prénom apparaît dans « Anniversaires du jour ». L'année n'est jamais affichée.",
                  value: user.birthDateVisible,
                  onChanged: (v) => toggle('birth', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Mon sexe',
                  subtitle: 'Visible sur ton profil par les membres.',
                  value: user.sexVisible,
                  onChanged: (v) => toggle('sex', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Ma profession et ma bio',
                  subtitle: 'Visibles sur ta fiche dans Ma communauté.',
                  value: user.professionVisible,
                  onChanged: (v) => toggle('profession', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Mon contact WhatsApp',
                  subtitle: 'Affiche le bouton WhatsApp sur ta fiche. Ton numéro reste caché.',
                  value: user.whatsappVisible,
                  onChanged: (v) => toggle('whatsapp', v),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Toujours visibles par les membres : ta photo, ton prénom, ton nom et ta section. Ton téléphone et ton e-mail ne sont visibles que par le bureau.",
                  style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Mes données',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _MenuRow(
                  icon: Icons.description_outlined,
                  title: 'Politique de confidentialité',
                  subtitle: 'Comment le club utilise tes données',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuRow(
                  icon: Icons.delete_outline_rounded,
                  title: 'Supprimer mon compte',
                  subtitle: 'Effacement sous 30 jours',
                  onTap: () => _showDeleteSheet(context, ref),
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
            'Confidentialité',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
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
          _ProfileSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ProfileSwitch extends StatelessWidget {
  const _ProfileSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? MuscColors.yellow : const Color(0xFFBDBDBD),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: value ? MuscColors.black : Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(36),
      child: InkWell(
        borderRadius: BorderRadius.circular(36),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.06),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: MuscColors.redDark, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF555555))),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.06),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.chevron_right_rounded, color: Color(0xFF555555), size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showDeleteSheet(BuildContext context, WidgetRef ref) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Supprimer ton compte ?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tes données personnelles seront effacées sous 30 jours. Tes paiements restent dans la comptabilité du club. Cette action est définitive.',
            style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 24),
          Material(
            color: MuscColors.black,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.pop(context, false),
              child: const SizedBox(
                height: 56,
                child: Center(
                  child: Text('Annuler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            shape: StadiumBorder(side: BorderSide(color: MuscColors.redDark, width: 2)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => Navigator.pop(context, true),
              child: const SizedBox(
                height: 56,
                child: Center(
                  child: Text(
                    'Supprimer mon compte',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.redDark),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  if (result == true && context.mounted) {
    showMuscSnack(context, 'Suppression demandée. Tes données seront effacées sous 30 jours.');
  }
}
