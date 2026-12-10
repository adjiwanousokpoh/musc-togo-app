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
                  subtitle: 'Jour et mois visibles des autres membres',
                  value: user.birthDateVisible,
                  onChanged: (v) => toggle('birth', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Mon sexe',
                  subtitle: 'Affiché sur ton profil public',
                  value: user.sexVisible,
                  onChanged: (v) => toggle('sex', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Ma profession et ma bio',
                  subtitle: 'Visibles des autres membres',
                  value: user.professionVisible,
                  onChanged: (v) => toggle('profession', v),
                ),
                const SizedBox(height: 8),
                _ToggleCard(
                  title: 'Mon contact WhatsApp',
                  subtitle: 'Les membres peuvent te contacter',
                  value: user.whatsappVisible,
                  onChanged: (v) => toggle('whatsapp', v),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ton nom, ta photo et ta section restent toujours visibles des membres.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF888888)),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Mes données',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _DataMenuItem(
                  title: 'Politique de confidentialité',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _DataMenuItem(
                  title: 'Supprimer mon compte',
                  onTap: () => _showDeleteSheet(context, ref),
                  destructive: true,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
          color: value ? MuscColors.yellow : const Color(0x59FFFFFF),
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

class _DataMenuItem extends StatelessWidget {
  const _DataMenuItem({required this.title, required this.onTap, this.destructive = false});
  final String title;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: destructive ? MuscColors.redDark : const Color(0xFFDDDDDD), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: destructive ? MuscColors.redDark : const Color(0xFF111111),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: destructive ? MuscColors.redDark : const Color(0xFF999999),
                  size: 20,
                ),
              ],
            ),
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
