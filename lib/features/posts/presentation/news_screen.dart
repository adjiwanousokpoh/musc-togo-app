import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../../../core/widgets/club_top_bar.dart';
import '../../events/presentation/event_ui.dart';
import '../domain/post.dart';
import 'post_ui.dart';

enum _Filter { all, events, messages }

/// Onglet « Annonces » (maquettes Annonces, AnnoncesBureau, AnnoncesVide,
/// AnnoncesHorsLigne). Le bureau voit en plus le bouton + pour publier.
class NewsScreen extends ConsumerStatefulWidget {
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  _Filter _filter = _Filter.all;

  bool _matches(Post p) => switch (_filter) {
        _Filter.all => true,
        _Filter.events => p.type == AnnouncementType.evenement,
        _Filter.messages => p.type == AnnouncementType.message,
      };

  Future<void> _refresh() async {
    ref.invalidate(postFeedProvider);
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context) {
    final canPublish = ref.watch(profileProvider).canManageClub;
    final async = ref.watch(postFeedProvider);
    final feed = async.value;
    final posts = (feed?.posts ?? const <Post>[]).where(_matches).toList();
    final hero = posts.firstOrNull;
    final rest = posts.skip(1).toList();

    return RefreshIndicator(
      color: MuscColors.red,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        children: [
          const ClubTopBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        canPublish ? 'Bureau : tu peux publier' : 'Les messages du bureau',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
                      const SizedBox(height: 4),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Annonces',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                        ),
                      ),
                    ],
                  ),
                ),
                if (canPublish)
                  Semantics(
                    button: true,
                    label: 'Nouvelle annonce',
                    excludeSemantics: true,
                    child: Material(
                      color: MuscColors.yellow,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.push(Routes.announcementNew),
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.add_rounded, color: Colors.black),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _FilterPills(value: _filter, onChanged: (f) => setState(() => _filter = f)),
          if (feed?.offline ?? false)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: _OfflineBanner(onRetry: _refresh),
            ),
          const SizedBox(height: 24),
          if (feed == null && async.isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator(color: MuscColors.red)),
            )
          else if (feed == null && async.hasError)
            _ErrorState(onRetry: _refresh)
          else if (posts.isEmpty)
            _EmptyState(filtered: _filter != _Filter.all)
          else ...[
            if (hero != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _HeroCard(post: hero),
              ),
            if (rest.isNotEmpty) const SizedBox(height: 24),
            for (final post in rest)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: _PostRow(post: post),
              ),
          ],
        ],
      ),
    );
  }
}

class _FilterPills extends StatelessWidget {
  const _FilterPills({required this.value, required this.onChanged});
  final _Filter value;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = {_Filter.all: 'Toutes', _Filter.events: 'Événements', _Filter.messages: 'Messages'};
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          for (final entry in labels.entries) ...[
            Semantics(
              selected: entry.key == value,
              button: true,
              child: Material(
                color: entry.key == value ? Colors.black : const Color(0xFFF4F4F4),
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => onChanged(entry.key),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.center,
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: entry.key == value ? FontWeight.w700 : FontWeight.w400,
                        color: entry.key == value ? MuscColors.yellow : const Color(0xFF111111),
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Annonce du haut : carte noire, photo, pastille « Épinglée », date de
/// l'événement lié en jaune.
class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = post.eventId == null ? null : ref.watch(eventLiveProvider(post.eventId!)).value;
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.announcement(post.id), extra: post),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (post.imageUrl != null || post.pinned)
              Stack(
                children: [
                  if (post.imageUrl != null)
                    ClubNetworkImage(url: post.imageUrl, width: double.infinity, height: 160)
                  else
                    const SizedBox(height: 56),
                  if (post.pinned)
                    const Positioned(left: 12, top: 12, child: _PinnedBadge()),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        post.type == AnnouncementType.evenement ? Icons.event_rounded : Icons.mail_outline_rounded,
                        size: 16,
                        color: MuscColors.yellow,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          event != null
                              ? 'Événement : ${eventDateTime(event.startsAt).toLowerCase()}'
                              : postTypeLabel(post),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MuscColors.yellow, fontFamily: MuscFonts.text),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.25, color: Colors.white, fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 8),
                  Text(postMeta(post), style: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD), fontFamily: MuscFonts.text)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedBadge extends StatelessWidget {
  const _PinnedBadge();

  @override
  Widget build(BuildContext context) => Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: MuscColors.yellow, borderRadius: BorderRadius.circular(14)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.push_pin_rounded, size: 14, color: Colors.black),
            SizedBox(width: 6),
            Text('Épinglée', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text)),
          ],
        ),
      );
}

class _PostRow extends StatelessWidget {
  const _PostRow({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push(Routes.announcement(post.id), extra: post),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 96),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClubNetworkImage(
              url: post.imageUrl,
              width: 96,
              height: 96,
              borderRadius: BorderRadius.circular(20),
              placeholder: PostPlaceholder(post: post),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PostTypeChip(post: post),
                      if (post.pinned) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.push_pin_rounded, size: 16, color: Color(0xFF555555), semanticLabel: 'Épinglée'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 6),
                  Text(postMeta(post), style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered});
  final bool filtered;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F4F4)),
              alignment: Alignment.center,
              child: const Icon(Icons.mail_outline_rounded, size: 40, color: Color(0xFF555555)),
            ),
            const SizedBox(height: 16),
            Text(
              filtered ? 'Aucune annonce de ce type' : "Pas encore d'annonce",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 8),
            const Text(
              'Le bureau publie ici les messages du fan club. Tu recevras une notification à chaque nouvelle annonce.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
          ],
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
        child: Column(
          children: [
            const Text(
              'Les annonces ne sont pas disponibles pour le moment.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
            TextButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      );
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          decoration: BoxDecoration(color: const Color(0xFF111111), borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, size: 20, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Pas de connexion. Tu vois la dernière version enregistrée.',
                  style: TextStyle(fontSize: 13, height: 1.4, color: Colors.white, fontFamily: MuscFonts.text),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: MuscColors.yellow, minimumSize: const Size(48, 48)),
                child: const Text('Réessayer', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      );
}
