import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../../events/domain/club_event.dart';
import '../../events/presentation/event_ui.dart';
import '../domain/post.dart';
import 'post_ui.dart';

const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

/// Détail d'une annonce (maquettes AnnonceDetail, AnnonceDetailEvenement,
/// AnnonceBureauDetail, AnnonceOptions, AnnonceSupprimer).
class AnnouncementDetailScreen extends ConsumerWidget {
  const AnnouncementDetailScreen({super.key, required this.postId, this.initial});

  final String postId;

  /// Annonce déjà connue (liste) : affichée tout de suite.
  final Post? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(postLiveProvider(postId));
    final post = async.hasValue ? async.value : initial;
    final canManage = ref.watch(profileProvider).canManageClub;

    if (post == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CircleButton(icon: Icons.chevron_left_rounded, label: 'Retour', onTap: () => _back(context)),
                const Spacer(),
                Center(
                  child: async.isLoading
                      ? const CircularProgressIndicator(color: MuscColors.red)
                      : const Text(
                          "Cette annonce n'existe plus.",
                          style: TextStyle(fontSize: 16, color: _muted, fontFamily: MuscFonts.text),
                        ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      );
    }

    final top = MediaQuery.of(context).padding.top;
    final hasImage = post.imageUrl != null;
    final actions = Row(
      children: [
        _CircleButton(icon: Icons.chevron_left_rounded, label: 'Retour', onTap: () => _back(context)),
        const Spacer(),
        if (canManage)
          _CircleButton(
            icon: Icons.more_horiz_rounded,
            label: "Options de l'annonce",
            onTap: () => _showOptions(context, ref, post),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 32),
        children: [
          if (hasImage)
            Stack(
              children: [
                ClubNetworkImage(url: post.imageUrl, width: double.infinity, height: 280),
                Positioned(left: 24, right: 24, top: top + 12, child: actions),
              ],
            )
          else
            Padding(padding: EdgeInsets.fromLTRB(24, top + 12, 24, 0), child: actions),
          Transform.translate(
            offset: Offset(0, hasImage ? -32 : 0),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PostTypeChip(post: post),
                      if (post.pinned) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.push_pin_rounded, size: 18, color: _muted, semanticLabel: 'Épinglée'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      post.title,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, color: _ink, fontFamily: MuscFonts.text),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Author(post: post),
                  const SizedBox(height: 16),
                  SelectableText(
                    post.body,
                    style: const TextStyle(fontSize: 16, height: 1.55, color: _ink, fontFamily: MuscFonts.text),
                  ),
                  if (post.eventId != null) ...[
                    const SizedBox(height: 24),
                    _LinkedEvent(eventId: post.eventId!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.news);
    }
  }
}

class _Author extends StatelessWidget {
  const _Author({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final local = post.publishedAt.toLocal();
    final ago = postAgo(local);
    final when = ago == 'hier' || ago.startsWith('il y a') || ago == "à l'instant"
        ? '${ago[0].toUpperCase()}${ago.substring(1)}, ${DateFormat("HH 'h' mm", 'fr_FR').format(local)}'
        : DateFormat("d MMMM y, HH 'h' mm", 'fr_FR').format(local);
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.red),
          alignment: Alignment.center,
          child: const Text('BU', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Le bureau', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text)),
            Text(
              '$when${post.editedAt != null ? ' · modifiée' : ''}',
              style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text),
            ),
          ],
        ),
      ],
    );
  }
}

/// Carte de l'événement lié et bouton « Je viens ».
class _LinkedEvent extends ConsumerStatefulWidget {
  const _LinkedEvent({required this.eventId});
  final String eventId;

  @override
  ConsumerState<_LinkedEvent> createState() => _LinkedEventState();
}

class _LinkedEventState extends ConsumerState<_LinkedEvent> {
  bool _working = false;
  bool? _override;

  Future<void> _toggle(ClubEvent event, bool going) async {
    setState(() => _working = true);
    try {
      final repository = ref.read(eventRepositoryProvider);
      if (going) {
        await repository.unregister(event.id);
      } else {
        await repository.register(event.id);
      }
      if (!mounted) return;
      setState(() => _override = !going);
      showEventSnack(context, going ? 'Ta participation est annulée.' : "C'est noté, tu viens !");
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(eventLiveProvider(widget.eventId)).value;
    if (event == null) return const SizedBox.shrink();
    final overview = ref.watch(attendanceOverviewProvider).value;
    final serverGoing = overview?.isGoing(event.id) ?? false;
    if (_override == serverGoing) _override = null;
    final going = _override ?? serverGoing;
    final count = overview?.countFor(event.id) ?? 0;
    final local = event.startsAt.toLocal();
    final hour = local.minute == 0 ? '${local.hour} h' : '${local.hour} h ${local.minute.toString().padLeft(2, '0')}';
    final day = DateFormat('EEE', 'fr_FR').format(local);
    final meta = [
      '${day[0].toUpperCase()}${day.substring(1)} $hour',
      if (event.location.isNotEmpty) event.location,
      '$count ${count > 1 ? 'viennent' : 'vient'}',
    ].join(' | ');
    final open = !event.isCancelled && event.startsAt.isAfter(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: const Color(0xFFF4F4F4),
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => context.push(Routes.eventDetail, extra: event),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: MuscColors.red, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat('MMM', 'fr_FR').format(local), style: const TextStyle(fontSize: 13, color: Colors.white, fontFamily: MuscFonts.text)),
                        Text('${local.day}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.isCancelled ? 'Événement annulé' : "Voir l'événement",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                        ),
                        const SizedBox(height: 2),
                        Text(meta, style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _ink),
                ],
              ),
            ),
          ),
        ),
        if (open && event.isFree) ...[
          const SizedBox(height: 16),
          if (going)
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(color: MuscColors.green, borderRadius: BorderRadius.circular(28)),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Tu viens', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _working ? null : () => _toggle(event, true),
                  style: TextButton.styleFrom(foregroundColor: _ink, minimumSize: const Size(48, 56)),
                  child: _working
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Je ne viens plus', style: TextStyle(fontSize: 16, decoration: TextDecoration.underline)),
                ),
              ],
            )
          else
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _working ? null : () => _toggle(event, false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MuscColors.yellow,
                  foregroundColor: Colors.black,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: _working
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('Je viens', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text)),
              ),
            ),
        ],
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Colors.black,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(dimension: 48, child: Icon(icon, color: Colors.white)),
          ),
        ),
      );
}

// ─────────────────────────────────────── Options du bureau

Future<void> _showOptions(BuildContext context, WidgetRef ref, Post post) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            _OptionTile(icon: Icons.edit_outlined, label: "Modifier l'annonce", onTap: () => Navigator.pop(sheet, 'edit')),
            _OptionTile(
              icon: Icons.push_pin_outlined,
              label: post.pinned ? "Retirer l'épingle" : 'Épingler en haut',
              onTap: () => Navigator.pop(sheet, 'pin'),
            ),
            _OptionTile(
              icon: Icons.delete_outline_rounded,
              label: "Supprimer l'annonce",
              color: MuscColors.redDark,
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(sheet),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: Color(0xFFDDDDDD)),
                ),
                child: const Text('Fermer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final repository = ref.read(postRepositoryProvider);
  switch (choice) {
    case 'edit':
      await context.push(Routes.announcementEdit, extra: post);
    case 'pin':
      try {
        await repository.setPinned(post.id, pinned: !post.pinned);
        if (context.mounted) {
          showEventSnack(context, post.pinned ? "L'annonce n'est plus épinglée." : 'Annonce épinglée en haut.');
        }
      } catch (error) {
        if (context.mounted) showEventSnack(context, eventErrorMessage(error), error: true);
      }
    case 'delete':
      final confirmed = await _confirmDelete(context);
      if (confirmed != true || !context.mounted) return;
      try {
        await repository.deletePost(post.id);
        if (!context.mounted) return;
        showEventSnack(context, 'Annonce supprimée.');
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(Routes.news);
        }
      } catch (error) {
        if (context.mounted) showEventSnack(context, eventErrorMessage(error), error: true);
      }
  }
}

Future<bool?> _confirmDelete(BuildContext context) => showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Supprimer cette annonce ?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 8),
              const Text(
                'Elle disparaît pour tous les membres. Tu ne pourras pas la récupérer.',
                style: TextStyle(fontSize: 16, height: 1.5, color: _muted, fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheet, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MuscColors.redDark,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Supprimer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheet, false),
                  style: TextButton.styleFrom(foregroundColor: _ink),
                  child: const Text('Annuler', style: TextStyle(fontSize: 16, decoration: TextDecoration.underline)),
                ),
              ),
            ],
          ),
        ),
      ),
    );

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.icon, required this.label, required this.onTap, this.color = _ink});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 16),
              Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color, fontFamily: MuscFonts.text)),
            ],
          ),
        ),
      );
}
