import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';
import 'event_options_sheet.dart';
import 'event_ui.dart';

final _isRegisteredProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, eventId) =>
      ref.watch(eventRepositoryProvider).watchIsRegistered(eventId),
);
final _attendeeSummaryProvider = StreamProvider.autoDispose
    .family<EventAttendeeSummary, String>(
      (ref, eventId) =>
          ref.watch(eventRepositoryProvider).watchAttendeeSummary(eventId),
    );

/// Détail d'un événement (maquettes ActiviteDetail, ActiviteDetailInscrit,
/// ActiviteAnnulee) : « Je viens » pour tous, menu ⋯ selon le rôle.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.event});
  final ClubEvent event;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  bool _working = false;
  bool? _registeredOverride;

  Future<void> _toggleParticipation(bool registered) async {
    setState(() => _working = true);
    try {
      final repository = ref.read(eventRepositoryProvider);
      if (registered) {
        await repository.unregister(widget.event.id);
      } else {
        await repository.register(widget.event.id);
      }
      if (!mounted) return;
      setState(() => _registeredOverride = !registered);
      ref.invalidate(_isRegisteredProvider(widget.event.id));
      showEventSnack(
        context,
        registered ? 'Ta participation est annulée.' : "C'est noté, tu es inscrit !",
      );
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event =
        ref.watch(eventLiveProvider(widget.event.id)).value ?? widget.event;
    final isPast = event.startsAt.isBefore(DateTime.now());
    final cancelled = event.isCancelled;
    final registered =
        _registeredOverride ??
        ref.watch(_isRegisteredProvider(event.id)).value ??
        false;
    final top = MediaQuery.of(context).padding.top + 12;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              ClubNetworkImage(
                url: event.imageUrl,
                width: double.infinity,
                height: 340,
              ),
              Transform.translate(
                offset: const Offset(0, -36),
                child: _ContentPanel(event: event, isPast: isPast),
              ),
              const SizedBox(height: 120),
            ],
          ),
          Positioned(
            top: top,
            left: 24,
            child: RoundIconButton(
              icon: Icons.chevron_left,
              label: 'Retour',
              onTap: () => context.pop(),
            ),
          ),
          Positioned(
            top: top,
            right: 24,
            child: RoundIconButton(
              icon: Icons.more_vert,
              label: "Plus d'options",
              onTap: () => showEventOptions(context, ref, event),
            ),
          ),
          if (!isPast && !cancelled)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomBar(
                registered: registered,
                working: _working,
                onToggle: () => _toggleParticipation(registered),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Content panel ─────────────────────────────────────────────────────────────

class _ContentPanel extends StatelessWidget {
  const _ContentPanel({required this.event, required this.isPast});
  final ClubEvent event;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final cancelled = event.isCancelled;
    final where = event.location.isEmpty ? '' : ', ${event.location}';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF1F1F1),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF111111),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${eventDateTime(event.startsAt)}$where',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
              if (isPast && !cancelled) const EventBadge.finished(),
            ],
          ),
          if (cancelled) ...[
            const SizedBox(height: 14),
            _CancelledBanner(reason: event.cancelReason),
          ],
          const SizedBox(height: 14),
          Text(
            event.title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: cancelled
                  ? const Color(0xFF888888)
                  : const Color(0xFF111111),
              decoration: cancelled ? TextDecoration.lineThrough : null,
              decorationThickness: cancelled ? 2 : null,
              fontFamily: MuscFonts.text,
              height: 1.15,
            ),
          ),
          if (event.description?.isNotEmpty ?? false) ...[
            const SizedBox(height: 14),
            Text(
              event.description!,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Color(0xFF555555),
                fontFamily: MuscFonts.text,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _ParticipantsBlock(event: event, isPast: isPast),
        ],
      ),
    );
  }
}

class _CancelledBanner extends StatelessWidget {
  const _CancelledBanner({this.reason});
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final motif = (reason?.isNotEmpty ?? false) ? 'Motif : $reason. ' : '';
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE3E4),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: MuscColors.red, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Événement annulé par le bureau. ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '${motif}Une nouvelle date sera proposée.'),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF5A0A0E),
                  fontFamily: MuscFonts.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Participants + lieu ───────────────────────────────────────────────────────

Future<void> _openMap(BuildContext context, String location) async {
  if (location.trim().isEmpty) return;
  final uri = Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': location,
  });
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    showEventSnack(context, "La carte n'a pas pu s'ouvrir.", error: true);
  }
}

class _ParticipantsBlock extends ConsumerWidget {
  const _ParticipantsBlock({required this.event, required this.isPast});

  final ClubEvent event;
  final bool isPast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(_attendeeSummaryProvider(event.id));

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: summary.when(
                    data: (value) => Row(
                      children: [
                        _AvatarStack(
                          attendees: value.previews,
                          total: value.count,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            value.count == 0
                                ? (isPast
                                      ? 'Aucun inscrit'
                                      : 'Sois le premier à venir')
                                : isPast
                                ? '${value.count} ${value.count == 1 ? 'membre inscrit' : 'membres inscrits'}'
                                : attendeesLabel(value.count),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF111111),
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    loading: () => const Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Chargement des inscrits…',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                      ],
                    ),
                    error: (_, _) => Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Impossible de charger les inscrits.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Réessayer',
                          onPressed: () =>
                              ref.invalidate(_attendeeSummaryProvider(event.id)),
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                ),
                if (event.location.isNotEmpty)
                  Semantics(
                    button: true,
                    label: 'Voir le lieu sur la carte',
                    child: GestureDetector(
                      onTap: () => _openMap(context, event.location),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: const Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFF111111),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (event.location.isNotEmpty)
            _MapPreview(
              location: event.location,
              onTap: () => _openMap(context, event.location),
            ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.attendees, required this.total});

  final List<EventAttendeePreview> attendees;
  final int total;

  @override
  Widget build(BuildContext context) {
    final visible = attendees.take(3).toList();
    final extra = total - visible.length;
    if (visible.isEmpty) {
      return Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: const Icon(Icons.people_outline, size: 18),
      );
    }
    final colors = [MuscColors.red, MuscColors.green, const Color(0xFF555555)];
    final slots = visible.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: 36 + (slots - 1) * 28.0,
      height: 36,
      child: Stack(
        children: [
          for (int i = 0; i < visible.length; i++)
            Positioned(
              left: i * 28.0,
              child: ClubAvatar(
                photoUrl: visible[i].photoUrl,
                initials: visible[i].initials,
                size: 36,
                backgroundColor: colors[i % colors.length],
                border: Border.all(color: const Color(0xFFEEF1F4), width: 3),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * 28.0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF5F0D8),
                  border: Border.all(color: const Color(0xFFEEF1F4), width: 3),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.location, required this.onTap});
  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ouvrir $location dans la carte',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 170,
          decoration: BoxDecoration(
            color: const Color(0xFFDCE2DC),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Stack(
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                    boxShadow: [
                      BoxShadow(
                        color: MuscColors.red.withValues(alpha: 0.35),
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: MuscColors.yellow,
                    size: 20,
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Text(
                  '$location · Ouvrir la carte',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF333333),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bottom bar ────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.registered,
    required this.working,
    required this.onToggle,
  });
  final bool registered;
  final bool working;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          if (registered) ...[
            Semantics(
              button: true,
              child: GestureDetector(
                onTap: working ? null : onToggle,
                child: const SizedBox(
                  height: 48,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Je ne viens plus',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF111111),
                        decoration: TextDecoration.underline,
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: SizedBox(
              height: 60,
              child: ElevatedButton(
                onPressed: working || registered ? null : onToggle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: registered
                      ? MuscColors.green
                      : MuscColors.yellow,
                  foregroundColor: registered ? Colors.white : Colors.black,
                  disabledBackgroundColor: registered
                      ? MuscColors.green
                      : const Color(0xFFE0E0E0),
                  disabledForegroundColor: registered
                      ? Colors.white
                      : Colors.black54,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: working
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (registered) ...[
                            const Icon(Icons.check, size: 18),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            registered ? 'Tu viens' : 'Je viens',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
