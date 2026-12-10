import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../auth/domain/auth_state.dart';
import '../data/onboarding_repository.dart';

/// Écran de lancement (parcours §1.1), maquette Claude Design « 1 — Rouge
/// plein » : logo, nom du club, sous-titre, barre de chargement et version.
///
/// Les préférences sont déjà chargées dans `main()`, donc l'attente se limite
/// à [displayDuration], bien en dessous des ~2 s maximum du parcours.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const displayDuration = Duration(milliseconds: 1200);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: SplashScreen.displayDuration,
  )..forward();
  Timer? _timer;
  String? _version;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.displayDuration, _goNext);
    PackageInfo.fromPlatform()
        .then((info) {
          if (mounted) setState(() => _version = info.version);
        })
        .catchError((Object _) {});
  }

  void _goNext() {
    if (!mounted) return;
    final next = routeAfterSplash(
      isSignedIn: ref.read(isSignedInProvider),
      hasSeenOnboarding: ref
          .read(onboardingRepositoryProvider)
          .hasSeenOnboarding,
    );
    context.go(next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Icônes blanches en haut, barre de navigation rouge en bas : l'écran
    // reste rouge d'un bord à l'autre.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        // Android 15 : pas de voile clair sur la barre à 3 boutons.
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: MuscColors.red,
        body: Stack(
          children: [
            // Logo et nom, centrés (remontés de 40 px comme sur la maquette).
            Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: const Offset(0, -40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ClubLogo(size: 220),
                    const SizedBox(height: 28),
                    Text(
                      'MUSC TOGO',
                      style: const TextStyle(
                        fontFamily: MuscFonts.display,
                        fontSize: 54,
                        height: 1,
                        letterSpacing: 3,
                        color: MuscColors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'SUPPORTERS CLUB · TOGO',
                      style: TextStyle(
                        fontFamily: MuscFonts.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3.5,
                        color: MuscColors.redTint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Barre de chargement et version, en bas.
            Positioned(
              left: 0,
              right: 0,
              bottom: 64,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: 'Chargement',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          width: 120,
                          height: 4,
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (context, _) => LinearProgressIndicator(
                              value: _progress.value,
                              backgroundColor: const Color(0x47000000),
                              color: MuscColors.white,
                              minHeight: 4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _version == null ? '' : 'v${_shortVersion(_version!)}',
                      style: const TextStyle(
                        fontFamily: MuscFonts.text,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                        color: MuscColors.redTint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// « 1.0.0 » → « 1.0 » (format de la maquette) ; « 1.2.3 » reste complet.
  static String _shortVersion(String version) =>
      version.endsWith('.0') && version.split('.').length == 3
      ? version.substring(0, version.length - 2)
      : version;
}
