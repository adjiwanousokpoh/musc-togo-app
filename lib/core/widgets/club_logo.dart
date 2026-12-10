import 'package:material_ui/material_ui.dart';

/// Logo MUSC TOGO.
///
/// Maquette « 1 — Rouge plein » : carré arrondi (16 px), pas de cercle.
/// Tant que le fichier manque, un emblème texte neutre s'affiche.
class ClubLogo extends StatelessWidget {
  const ClubLogo({super.key, this.size = 160});

  static const assetPath = 'assets/images/logo.jpg';

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo MUSC TOGO',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) =>
                _LogoPlaceholder(size: size),
          ),
        ),
      ),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  const _LogoPlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: size * 0.03),
      ),
      child: Center(
        child: Text(
          'MUSC\nTOGO',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.18,
            fontWeight: FontWeight.w900,
            height: 1.05,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
