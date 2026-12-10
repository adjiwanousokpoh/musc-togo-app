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
                  subtitle: '+228 90 00 69 23',
                  onTap: () => launchUrl(Uri.parse('tel:+22890006923')),
                ),
                const SizedBox(height: 8),
                _ContactItem(
                  icon: Icons.email_rounded,
                  title: 'Ecrire au bureau',
                  subtitle: 'musctogo@example.com',
                  onTap: () => launchUrl(Uri.parse('mailto:musctogo@example.com')),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Questions frequentes',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 12),
                const _FaqItem(
                  question: 'Comment payer ma cotisation ?',
                  answer: "Remets ta cotisation en especes a un tresorier. Il l'enregistre dans l'app : ton statut passe a jour et tu recois ton recu.",
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: "Ma carte ne s'affiche pas",
                  answer: 'Verifie que ta cotisation est a jour. Si le probleme persiste, contacte le bureau.',
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: 'Comment changer de numero ?',
                  answer: 'Pour changer de numero de telephone, contacte le bureau. Ils mettront a jour ton compte.',
                ),
                const SizedBox(height: 8),
                const _FaqItem(
                  question: 'Je ne recois pas le code',
                  answer: 'Verifie tes spams. Si tu ne recois toujours rien, essaie avec une autre adresse e-mail ou contacte le bureau.',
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
      color: MuscColors.black,
      borderRadius: BorderRadius.circular(36),
      child: InkWell(
        borderRadius: BorderRadius.circular(36),
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: MuscColors.yellow, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(_expanded ? 24 : 28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.answer,
                    style: TextStyle(fontSize: 13, height: 1.5, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
