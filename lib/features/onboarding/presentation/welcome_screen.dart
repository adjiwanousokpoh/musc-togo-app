import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/config.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_flow.dart';

/// Écran de bienvenue (parcours §1.3), maquette Claude Design « Bienvenue » :
/// photo fondue dans le rouge, « Entre dans le club », puis « Créer un compte »
/// (demande d'adhésion) ou « Se connecter ». Pas de mode visiteur : l'app est
/// réservée aux membres validés (décision du 10 déc.).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final height = MediaQuery.sizeOf(context).height;
    final photoHeight = height * 520 / 844;

    void go(AuthMode mode, String route) {
      ref.read(authFlowProvider.notifier).start(mode);
      context.push(route);
    }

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
        backgroundColor: MuscColors.redDark,
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: photoHeight,
              child: Image.asset(
                'assets/images/onboarding/welcome.jpg',
                fit: BoxFit.cover,
                semanticLabel: l10n.welcomePhotoLabel,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 160,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x80000000), Color(0x00000000)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: photoHeight - height * 240 / 844,
              height: height * 244 / 844,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.6, 1],
                    colors: [Color(0x009B1117), Color(0xCC9B1117), MuscColors.redDark],
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 24,
              top: 0,
              child: SafeArea(
                child: Padding(padding: EdgeInsets.only(top: 16), child: ClubLogo(size: 64)),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontSize: 36,
                              height: 1.12,
                              letterSpacing: -0.5,
                              color: MuscColors.white,
                            ),
                            children: [
                              TextSpan(
                                text: l10n.welcomeTitleLine1,
                                style: const TextStyle(fontWeight: FontWeight.w300),
                              ),
                              const TextSpan(text: '\n'),
                              TextSpan(
                                text: l10n.welcomeTitleLine2,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.welcomeSubtitle,
                        style: const TextStyle(fontSize: 16, height: 1.5, color: Color(0xD1FFFFFF)),
                      ),
                      const SizedBox(height: 40),
                      _CreateAccountButton(
                        label: l10n.welcomeCreateAccount,
                        onPressed: () => go(AuthMode.signUp, Routes.signUp),
                      ),
                      const SizedBox(height: 12),
                      _SignInButton(
                        label: l10n.welcomeSignIn,
                        onPressed: () => go(AuthMode.signIn, Routes.signIn),
                      ),
                      if (ref.watch(appConfigProvider).backend == Backend.fake) ...[
                        const SizedBox(height: 16),
                        _DemoButton(onPressed: () {
                          final demo = ref.read(demoBackendProvider);
                          demo.signInAs('membre-a-jour');
                          context.go(Routes.home);
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton jaune 64 px : rond noir avec flèche jaune, puis le libellé.
class _CreateAccountButton extends StatelessWidget {
  const _CreateAccountButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(32)),
        boxShadow: [BoxShadow(color: Color(0x733C0408), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Material(
        color: MuscColors.yellow,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 24, 0),
              child: Row(
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(color: MuscColors.black, shape: BoxShape.circle),
                    child: SizedBox.square(
                      dimension: 52,
                      child: Icon(Icons.arrow_forward_rounded, color: MuscColors.yellow, size: 22),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.black),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton démo, visible uniquement en mode fake.
class _DemoButton extends StatelessWidget {
  const _DemoButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: const Text(
        'Connexion démo (Kossi, membre)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Color(0x99FFFFFF), decoration: TextDecoration.underline, decorationColor: Color(0x99FFFFFF)),
      ),
    );
  }
}

/// Bouton noir 56 px, bordure blanche.
class _SignInButton extends StatelessWidget {
  const _SignInButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MuscColors.black,
      shape: const StadiumBorder(side: BorderSide(color: Color(0x99FFFFFF), width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
