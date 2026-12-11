import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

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
                const Text(
                  'Contacter le bureau',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                _ContactItem(
                  icon: Icons.phone_rounded,
                  title: 'Appeler le bureau',
                  subtitle: '+228 [numéro du bureau]',
                  onTap: () => launchUrl(Uri.parse('tel:+228')),
                ),
                const SizedBox(height: 8),
                _ContactItem(
                  icon: Icons.email_rounded,
                  title: 'Écrire au bureau',
                  subtitle: '[e-mail de l\'association]',
                  onTap: () => launchUrl(Uri.parse('mailto:musctogo@example.com')),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Questions fréquentes',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                const _FaqItem(
                  question: 'Comment payer ma cotisation ?',
                  answer: "Remets ta cotisation en espèces à un trésorier. Il l'enregistre dans l'app : ton statut passe à jour et tu reçois ton reçu.",
                  initiallyExpanded: true,
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: "Ma carte ne s'affiche pas",
                  answer: 'Vérifie que ta cotisation est à jour. Si le problème persiste, contacte le bureau.',
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: 'Comment changer de numéro ?',
                  answer: 'Pour changer de numéro de téléphone, contacte le bureau. Ils mettront à jour ton compte.',
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: 'Je ne reçois pas le code',
                  answer: 'Vérifie tes spams. Si tu ne reçois toujours rien, essaie avec une autre adresse e-mail ou contacte le bureau.',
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
            'Aide et contact',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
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
                  mainAxisAlignment: MainAxisAlignment.center,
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

class _FaqItem extends StatefulWidget {
  const _FaqItem({required this.question, required this.answer, this.initiallyExpanded = false});
  final String question;
  final String answer;
  final bool initiallyExpanded;

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    if (_expanded) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F4F4),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _expanded = false),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
                    ),
                  ),
                  const RotatedBox(
                    quarterTurns: 1,
                    child: Icon(Icons.chevron_right_rounded, color: Color(0xFF111111), size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.answer,
              style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
            ),
          ],
        ),
      );
    }

    return Material(
      color: MuscColors.black,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => setState(() => _expanded = true),
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
