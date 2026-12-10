import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../data/onboarding_repository.dart';

/// Présentation en 4 slides, au premier lancement seulement (parcours §1.2),
/// maquettes Claude Design « Onboarding 1/4 » à « 4/4 » : photo plein écran
/// fondue dans le rouge, barre d'étapes, « Passer », titre sur deux lignes
/// (une fine, une grasse), bouton retour rond et bouton « Suivant » en pilule.
///
/// « Passer » mène à la dernière slide, puis à l'écran de bienvenue.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _SlideData {
  const _SlideData({
    required this.photo,
    required this.photoLabel,
    required this.line1,
    required this.line2,
    required this.body,
    this.eyebrow,
    this.boldFirst = false,
  });

  final String photo;
  final String photoLabel;
  final String? eyebrow;
  final String line1;
  final String line2;

  /// Titre en gras sur la 1re ligne (slide 3) au lieu de la 2e.
  final bool boldFirst;
  final String body;
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _transition = Duration(milliseconds: 300);

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingRepositoryProvider).markSeen();
    if (mounted) context.go(Routes.welcome);
  }

  void _goTo(int page) => _controller.animateToPage(page, duration: _transition, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = [
      _SlideData(
        photo: 'assets/images/onboarding/onboarding1.jpg',
        photoLabel: l10n.onboarding1PhotoLabel,
        eyebrow: l10n.onboarding1Eyebrow,
        line1: l10n.onboarding1Line1,
        line2: l10n.onboarding1Line2,
        body: l10n.onboarding1Body,
      ),
      _SlideData(
        photo: 'assets/images/onboarding/onboarding2.jpg',
        photoLabel: l10n.onboarding2PhotoLabel,
        line1: l10n.onboarding2Line1,
        line2: l10n.onboarding2Line2,
        body: l10n.onboarding2Body,
      ),
      _SlideData(
        photo: 'assets/images/onboarding/onboarding3.jpg',
        photoLabel: l10n.onboarding3PhotoLabel,
        line1: l10n.onboarding3Line1,
        line2: l10n.onboarding3Line2,
        body: l10n.onboarding3Body,
        boldFirst: true,
      ),
      _SlideData(
        photo: 'assets/images/onboarding/onboarding4.jpg',
        photoLabel: l10n.onboarding4PhotoLabel,
        line1: l10n.onboarding4Line1,
        line2: l10n.onboarding4Line2,
        body: l10n.onboarding4Body,
      ),
    ];
    final last = slides.length - 1;
    final isLast = _page == last;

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
            // Photo et textes : glissent d'une slide à l'autre.
            PageView(
              controller: _controller,
              onPageChanged: (page) => setState(() => _page = page),
              children: [for (final slide in slides) _Slide(slide)],
            ),
            // En haut : logo, étapes, « Passer ».
            Positioned(
              left: 20,
              right: 20,
              top: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      const _LogoTile(),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _StepBar(
                          count: slides.length,
                          current: _page,
                          label: l10n.onboardingPageLabel(_page + 1, slides.length),
                        ),
                      ),
                      const SizedBox(width: 18),
                      _SkipButton(
                        label: l10n.onboardingSkip,
                        onPressed: isLast ? _finish : () => _goTo(last),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // En bas : retour et « Suivant » / « Commencer ».
            Positioned(
              left: 20,
              right: 20,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Row(
                    children: [
                      _BackButton(
                        label: l10n.onboardingPrevious,
                        onPressed: _page == 0 ? null : () => _goTo(_page - 1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NextButton(
                          label: isLast ? l10n.onboardingStart : l10n.onboardingNext,
                          onPressed: isLast ? _finish : () => _goTo(_page + 1),
                        ),
                      ),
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

/// Une slide : photo sur les 71 % du haut (600 / 844 sur la maquette), voile
/// sombre en haut pour lire la barre d'étapes, fondu vers le rouge en bas, puis
/// le texte.
class _Slide extends StatelessWidget {
  const _Slide(this.data);

  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final photoHeight = height * 600 / 844;
    const white = MuscColors.white;
    TextStyle titleStyle(bool bold) => TextStyle(
          fontSize: 36,
          height: 1.12,
          letterSpacing: -0.5,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w300,
          color: white,
        );

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: photoHeight,
          child: Image.asset(
            data.photo,
            fit: BoxFit.cover,
            semanticLabel: data.photoLabel,
            // Photo absente (fichier hors Git) : le fond rouge suffit.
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
          top: photoHeight - height * 270 / 844,
          height: height * 272 / 844,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.55, 1],
                colors: [Color(0x009B1117), Color(0xBF9B1117), MuscColors.redDark],
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 150,
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (data.eyebrow != null) ...[
                  Text(
                    data.eyebrow!,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xD9FFFFFF)),
                  ),
                  const SizedBox(height: 14),
                ],
                Semantics(
                  header: true,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: data.line1, style: titleStyle(data.boldFirst)),
                        const TextSpan(text: '\n'),
                        TextSpan(text: data.line2, style: titleStyle(!data.boldFirst)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  data.body,
                  style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xD1FFFFFF)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) => const ClubLogo(size: 52);
}

/// Barre d'étapes : 4 traits, celui de la slide en cours en jaune.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.count, required this.current, required this.label});

  final int count;
  final int current;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i == current ? MuscColors.yellow : const Color(0x59FFFFFF),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x2EFFFFFF),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: MuscColors.white),
          ),
        ),
      ),
    );
  }
}

/// Bouton retour rond ; atténué et inactif sur la 1re slide.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Material(
          color: Colors.transparent,
          shape: CircleBorder(
            side: BorderSide(color: enabled ? const Color(0x59FFFFFF) : const Color(0x33FFFFFF), width: 1.5),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: const SizedBox.square(
              dimension: 60,
              child: Icon(Icons.arrow_back_rounded, color: MuscColors.white, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton « Suivant » en pilule : rond noir avec flèche jaune, libellé, chevrons.
class _NextButton extends StatelessWidget {
  const _NextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x29FFFFFF),
      shape: const StadiumBorder(side: BorderSide(color: Color(0x38FFFFFF), width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(7, 0, 18, 0),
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
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: MuscColors.white),
                  ),
                ),
                const ExcludeSemantics(child: _Chevrons()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Trois chevrons de plus en plus nets (››› de la maquette).
class _Chevrons extends StatelessWidget {
  const _Chevrons();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final opacity in const [0.4, 0.7, 1.0])
          Opacity(
            opacity: opacity,
            child: const Icon(Icons.chevron_right_rounded, color: MuscColors.white, size: 18),
          ),
      ],
    );
  }
}
