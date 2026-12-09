import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/coming_soon_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../l10n/app_localizations.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      // Écrans d'attente, remplacés par les tâches T10 (connexion SMS) et
      // suivantes.
      GoRoute(
        path: Routes.signUp,
        builder: (context, state) =>
            ComingSoonScreen(title: AppLocalizations.of(context).signUpTitle),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) =>
            ComingSoonScreen(title: AppLocalizations.of(context).signInTitle),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            ComingSoonScreen(title: AppLocalizations.of(context).homeTitle),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
