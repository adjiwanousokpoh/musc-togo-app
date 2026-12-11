import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';

/// Liste des annonces (avec l'état hors connexion).
final postFeedProvider = StreamProvider.autoDispose<PostFeed>(
  (ref) => ref.watch(postRepositoryProvider).watchFeed(ref.watch(profileProvider)),
);

/// Une annonce à jour (null si supprimée).
final postLiveProvider = StreamProvider.autoDispose.family<Post?, String>(
  (ref, id) => ref.watch(postRepositoryProvider).watchPost(id),
);

String postTypeLabel(Post post) => post.type == AnnouncementType.evenement ? 'Événement' : 'Message';

/// « il y a 20 min », « il y a 2 h », « hier », « 6 déc. », « 6 déc. 2025 ».
String postAgo(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = date.toLocal();
  final diff = current.difference(local);
  if (diff.inMinutes < 1) return "à l'instant";
  if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) return 'il y a ${diff.inHours} h';
  if (today.difference(day).inDays == 1) return 'hier';
  return local.year == current.year
      ? DateFormat('d MMM', 'fr_FR').format(local)
      : DateFormat('d MMM y', 'fr_FR').format(local);
}

/// « Le bureau | il y a 2 h · modifiée »
String postMeta(Post post) =>
    'Le bureau | ${postAgo(post.publishedAt)}${post.editedAt != null ? ' · modifiée' : ''}';

/// Pastille de type : « Message » (gris) ou « Événement » (rouge clair).
class PostTypeChip extends StatelessWidget {
  const PostTypeChip({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final isEvent = post.type == AnnouncementType.evenement;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isEvent ? const Color(0xFFFDECEC) : const Color(0xFFEDEDED),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isEvent) ...[
            const Icon(Icons.event_rounded, size: 14, color: MuscColors.redDark),
            const SizedBox(width: 6),
          ],
          Text(
            postTypeLabel(post),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isEvent ? MuscColors.redDark : const Color(0xFF111111),
              fontFamily: MuscFonts.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vignette d'une annonce sans photo.
class PostPlaceholder extends StatelessWidget {
  const PostPlaceholder({super.key, required this.post, this.size = 96, this.radius = 20});
  final Post post;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(radius)),
        alignment: Alignment.center,
        child: Icon(
          post.type == AnnouncementType.evenement ? Icons.event_rounded : Icons.mail_outline_rounded,
          size: size * 0.32,
          color: const Color(0xFF555555),
        ),
      );
}
