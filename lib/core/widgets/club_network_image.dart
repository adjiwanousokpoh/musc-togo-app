import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Image distante avec cache disque et placeholder gris.
/// [url] null ou vide → placeholder directement.
class ClubNetworkImage extends StatelessWidget {
  const ClubNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFCCCCCC),
          child: const Icon(Icons.image_outlined, color: Color(0xFF999999), size: 36),
        );

    if (url == null || url!.isEmpty) return _clip(fallback);

    return _clip(
      CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => Container(width: width, height: height, color: const Color(0xFFE0E0E0)),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }

  Widget _clip(Widget child) {
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }
}

/// Avatar circulaire avec initiales en fallback.
class ClubAvatar extends StatelessWidget {
  const ClubAvatar({
    super.key,
    required this.photoUrl,
    required this.initials,
    required this.size,
    this.backgroundColor = const Color(0xFF555555),
    this.border,
  });

  final String? photoUrl;
  final String initials;
  final double size;
  final Color backgroundColor;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor, border: border),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.33,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );

    if (photoUrl == null || photoUrl!.isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(width: size, height: size, color: const Color(0xFFE0E0E0)),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}
