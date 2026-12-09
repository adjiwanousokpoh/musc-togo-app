import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../auth/domain/auth_state.dart';
import '../data/onboarding_repository.dart';

/// Écran de lancement (parcours §1.1) : logo seul, centré, sur fond rouge.
///
/// Les préférences sont déjà chargées dans `main()`, donc l'attente se limite
/// à [displayDuration], bien en dessous des ~2 s maximum du parcours.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const displayDuration = Duration(milliseconds: 1200);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.displayDuration, _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final next = routeAfterSplash(
      isSignedIn: ref.read(isSignedInProvider),
      hasSeenOnboarding: ref.read(onboardingRepositoryProvider).hasSeenOnboarding,
    );
    context.go(next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: MuscColors.red,
      body: Center(child: ClubLogo(size: 180)),
    );
  }
}
