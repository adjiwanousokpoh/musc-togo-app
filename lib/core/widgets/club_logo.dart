import 'package:material_ui/material_ui.dart';

/// Logo MUSC TOGO.
///
/// Lu depuis un seul fichier, `assets/images/logo.jpg`, que fournit
/// Adjiwanou (décision du 9 déc. : garder le logo actuel ; son usage sur le
/// Play Store reste à trancher par le bureau). Le logo a un fond blanc : il
/// est posé dans un cercle blanc pour rester net sur le fond rouge. Tant que
/// le fichier manque, un emblème texte neutre s'affiche à la place.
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
        child: Image.asset(
          assetPath,
          excludeFromSemantics: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
              _WhiteDisc(size: size, child: child),
          errorBuilder: (context, error, stackTrace) =>
              _LogoPlaceholder(size: size),
        ),
      ),
    );
  }
}

class _WhiteDisc extends StatelessWidget {
  const _WhiteDisc({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      // Marge de 15 % : un carré inscrit dans le cercle n'en dépasse pas,
      // et le découpage rond retire les coins du fond blanc de l'image.
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(size * 0.15),
          child: FittedBox(child: child),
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
