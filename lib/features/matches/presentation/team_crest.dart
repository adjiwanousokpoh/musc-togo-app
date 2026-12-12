import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Écusson d'équipe dans un rond blanc. Manchester United : logo du fan club
/// (pas de logo officiel MU dans l'app). Adversaire : écusson football-data.org,
/// ou un bouclier si l'image manque.
class TeamCrest extends StatelessWidget {
  const TeamCrest({super.key, required this.isManU, this.url, this.size = 36});
  final bool isManU;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.shield_outlined, size: size * 0.55, color: Colors.black38);
    final src = url?.replaceFirst(RegExp(r'\.svg$'), '.png');
    final Widget image = isManU
        ? ClipOval(child: Image.asset('assets/images/logo.jpg', fit: BoxFit.cover))
        : src == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: src,
                fit: BoxFit.contain,
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(isManU ? 0 : size * 0.14),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        alignment: Alignment.center,
        child: image,
      ),
    );
  }
}
