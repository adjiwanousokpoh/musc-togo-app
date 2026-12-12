import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Écusson officiel de Manchester United (football-data.org, équipe 66).
/// Décision d'Adjiwanou du 11 déc. : vrai écusson du club dans les matchs.
const manUnitedCrest = 'https://crests.football-data.org/66.png';

/// Écusson d'équipe dans un rond blanc (football-data.org), ou un bouclier si
/// l'image manque.
class TeamCrest extends StatelessWidget {
  const TeamCrest({super.key, required this.isManU, this.url, this.size = 36});
  final bool isManU;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.shield_outlined, size: size * 0.55, color: Colors.black38);
    final src = isManU ? manUnitedCrest : url?.replaceFirst(RegExp(r'\.svg$'), '.png');
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        alignment: Alignment.center,
        child: src == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: src,
                fit: BoxFit.contain,
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
