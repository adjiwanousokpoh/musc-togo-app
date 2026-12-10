import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/post.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return SafeArea(
      child: StreamBuilder<List<Post>>(
        stream: ref.watch(postRepositoryProvider).watchPosts(profile),
        builder: (context, snapshot) {
          final posts = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
            children: [
              const Text(
                'Annonces du club',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
              if (posts.isNotEmpty)
                ...posts.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _PostCard(post: p),
                    ))
              else
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.article_outlined, size: 64, color: Color(0xFFCCCCCC)),
                        SizedBox(height: 16),
                        Text(
                          'Aucune annonce pour le moment',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Les annonces du bureau apparaîtront ici.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF999999), fontFamily: MuscFonts.text),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});
  final Post post;

  String get _timeAgo {
    final diff = DateTime.now().difference(post.publishedAt);
    if (diff.inDays > 30) return DateFormat('d MMM yyyy', 'fr_FR').format(post.publishedAt);
    if (diff.inDays > 0) return 'Il y a ${diff.inDays} j';
    if (diff.inHours > 0) return 'Il y a ${diff.inHours} h';
    if (diff.inMinutes > 0) return 'Il y a ${diff.inMinutes} min';
    return 'À l\'instant';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(
                post.imageUrl!,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: double.infinity,
                  height: 180,
                  color: const Color(0xFFEDEDED),
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_outlined, size: 48, color: Color(0xFFCCCCCC)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (post.pinned) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: MuscColors.yellow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Épinglé', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text)),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      _timeAgo,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF999999), fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  post.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                ),
                if (post.body.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    post.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Lire la suite',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MuscColors.redDark, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, size: 16, color: MuscColors.redDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
