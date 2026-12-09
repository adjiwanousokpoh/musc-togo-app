import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../../l10n/app_localizations.dart';

/// Écran de bienvenue (parcours §1.3) : créer un compte, se connecter, ou
/// continuer sans compte.
///
/// « Continuer sans compte » dépend du point 5 du parcours (qui voit les
/// actus et les matchs sans compte), pas encore tranché par le bureau :
/// mettre [showGuestAccess] à `false` le retire.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const showGuestAccess = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: MuscColors.red,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Center(child: ClubLogo(size: 150)),
              const SizedBox(height: 32),
              Text(
                l10n.welcomeTitle,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  color: MuscColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(color: MuscColors.white),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: MuscColors.white,
                  foregroundColor: MuscColors.red,
                ),
                onPressed: () => context.push(Routes.signUp),
                child: Text(l10n.welcomeCreateAccount),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: MuscColors.white,
                  side: const BorderSide(color: MuscColors.white),
                ),
                onPressed: () => context.push(Routes.signIn),
                child: Text(l10n.welcomeSignIn),
              ),
              if (showGuestAccess) ...[
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: MuscColors.white),
                  onPressed: () => context.go(Routes.home),
                  child: Text(l10n.welcomeContinueAsGuest),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
