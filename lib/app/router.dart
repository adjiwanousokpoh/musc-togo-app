import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/application/auth_flow.dart';
import '../features/auth/presentation/code_screen.dart';
import '../features/auth/presentation/identifier_screen.dart';
import '../features/auth/presentation/profile_form_screen.dart';
import '../features/auth/presentation/request_sent_screen.dart';
import '../features/auth/presentation/rules_screen.dart';
import '../features/members/presentation/home_gate.dart';
import '../features/members/presentation/profile_only_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute page(String path, GoRouterWidgetBuilder builder) => GoRoute(path: path, builder: builder);

  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      page(Routes.splash, (_, _) => const SplashScreen()),
      page(Routes.onboarding, (_, _) => const OnboardingScreen()),
      page(Routes.welcome, (_, _) => const WelcomeScreen()),
      page(Routes.signUp, (_, _) => const IdentifierScreen(mode: AuthMode.signUp)),
      page(Routes.signUpCode, (_, _) => const CodeScreen()),
      page(Routes.signUpProfile, (_, _) => const ProfileFormScreen()),
      page(Routes.signUpRules, (_, _) => const RulesScreen()),
      page(Routes.signUpSent, (_, _) => const RequestSentScreen()),
      page(Routes.signIn, (_, _) => const IdentifierScreen(mode: AuthMode.signIn)),
      page(Routes.signInCode, (_, _) => const CodeScreen()),
      page(Routes.myProfile, (_, _) => const ProfileOnlyScreen()),
      page(Routes.signUpRulesResend, (_, _) => const RulesScreen(resend: true)),
      page(Routes.home, (_, _) => const HomeGate()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
