import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';
import 'event_options_sheet.dart';
import 'event_ui.dart';

/// Gérer un événement, bureau (maquette ActiviteGerer) : chiffres, pointage
/// du jour J, relance des inscrits, annonce et annulation.
class EventManageScreen extends ConsumerStatefulWidget {
  const EventManageScreen({super.key, required this.event});
  final ClubEvent event;

  @override
  ConsumerState<EventManageScreen> createState() => _EventManageScreenState();
}

class _EventManageScreenState extends ConsumerState<EventManageScreen> {
  final _pending = <String>{};
  bool _reminding = false;

  Future<void> _togglePresence(AttendeeWithStatus entry) async {
    final uid = entry.user.uid;
    if (_pending.contains(uid)) return;
    setState(() => _pending.add(uid));
    try {
      await ref
          .read(eventRepositoryProvider)
          .setPresence(
            widget.event.id,
            uid,
            present: entry.status != EventAttendanceStatus.present,
          );
      ref.invalidate(attendeesWithStatusProvider(widget.event.id));
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _pending.remove(uid));
    }
  }

  Future<void> _remind() async {
    setState(() => _reminding = true);
    try {
      final sent = await ref
          .read(eventRepositoryProvider)
          .remindAttendees(widget.event.id);
      if (!mounted) return;
      showEventSnack(
        context,
        sent == 0
            ? 'Personne à relancer pour le moment.'
            : sent == 1
            ? '1 inscrit a reçu un rappel.'
            : '$sent inscrits ont reçu un rappel.',
      );
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _reminding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event =
        ref.watch(eventLiveProvider(widget.event.id)).value ?? widget.event;
    final profile = ref.watch(profileProvider);
    final attendeesAsync = ref.watch(attendeesWithStatusProvider(event.id));
    final attendees = attendeesAsync.value ?? const <AttendeeWithStatus>[];
    final counted = attendees
        .where(
          (a) =>
              a.status == EventAttendanceStatus.registered ||
              a.status == EventAttendanceStatus.present,
        )
        .toList();
    final presentCount = counted
        .where((a) => a.status == EventAttendanceStatus.present)
        .length;
    final isPast = event.startsAt.isBefore(DateTime.now());
    final cancelled = event.isCancelled;
    final top = MediaQuery.of(context).padding.top + 12;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              ClubNetworkImage(
                url: event.imageUrl,
                width: double.infinity,
                height: 260,
              ),
              Positioned(
                top: top,
                left: 24,
                child: RoundIconButton(
                  icon: Icons.chevron_left,
                  label: 'Retour',
                  glass: true,
                  onTap: () => context.pop(),
                ),
              ),
              if (!cancelled)
                Positioned(
                  top: top,
                  right: 24,
                  child: RoundIconButton(
                    icon: Icons.edit_outlined,
                    label: "Modifier l'événement",
                    glass: true,
                    onTap: () => context.push(Routes.eventForm, extra: event),
                  ),
                ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -36),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (cancelled)
                        const EventBadge.cancelled()
                      else if (isPast)
                        const EventBadge.finished()
                      else
                        const EventBadge.published(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          eventDateTime(event.startsAt),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF111111),
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ),
                    ],
                  ),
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
                      fontFamily: MuscFonts.text,
                      height: 1.15,
                    ),
                  ),
                  if (cancelled && (event.cancelReason?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Motif : ${event.cancelReason}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: MuscColors.redDark,
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Stat(
                        value: '${counted.length}',
                        label: 'inscrits',
                        color: const Color(0xFFF7EF7A),
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        value: '$presentCount',
                        label: 'présents',
                        color: const Color(0xFFCFF0D9),
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        value: event.capacity > 0
                            ? '${(event.capacity - counted.length).clamp(0, event.capacity)}'
                            : '∞',
                        label: 'places libres',
                        color: const Color(0xFFE8E8F4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Pointage du jour J',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Appuie sur « Présent » à l’arrivée de chaque membre.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF555555),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  attendeesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Impossible de charger les inscrits.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF555555),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(
                              attendeesWithStatusProvider(event.id),
                            ),
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    ),
                    data: (_) => counted.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'Aucun inscrit pour le moment.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF555555),
                                fontFamily: MuscFonts.text,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (final entry in counted)
                                _AttendeeRow(
                                  entry: entry,
                                  busy: _pending.contains(entry.user.uid),
                                  enabled: !cancelled,
                                  onToggle: () => _togglePresence(entry),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),
                  if (!isPast && !cancelled) ...[
                    _WideButton(
                      label: 'Relancer les inscrits',
                      background: MuscColors.yellow,
                      foreground: Colors.black,
                      busy: _reminding,
                      onPressed: counted.isEmpty ? null : _remind,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (!cancelled)
                    _WideButton(
                      label: 'Publier une annonce',
                      background: Colors.black,
                      foreground: Colors.white,
                      onPressed: () =>
                          context.push(Routes.eventAnnouncement, extra: event),
                    ),
                  if (profile.canCancelEvents && !isPast && !cancelled) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            confirmEventCancellation(context, ref, event),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text(
                          "Annuler l'événement",
                          style: TextStyle(
                            fontSize: 16,
                            color: MuscColors.redDark,
                            decoration: TextDecoration.underline,
                            decorationColor: MuscColors.redDark,
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Un motif est demandé. Les inscrits sont prévenus.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555555),
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111111),
              fontFamily: MuscFonts.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF333333),
              fontFamily: MuscFonts.text,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AttendeeRow extends StatelessWidget {
  const _AttendeeRow({
    required this.entry,
    required this.busy,
    required this.enabled,
    required this.onToggle,
  });
  final AttendeeWithStatus entry;
  final bool busy;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final user = entry.user;
    final present = entry.status == EventAttendanceStatus.present;
    final name = user.fullName.isEmpty ? 'Membre' : user.fullName;
    final initials = [user.firstName, user.lastName]
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return SizedBox(
      height: 60,
      child: Row(
        children: [
          ClubAvatar(
            photoUrl: user.photoUrl,
            initials: initials.isEmpty ? '?' : initials,
            size: 44,
            backgroundColor: MuscColors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
          Semantics(
            checked: present,
            label: '$name présent',
            child: GestureDetector(
              onTap: enabled && !busy ? onToggle : null,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: present ? MuscColors.green : const Color(0xFFF1F1F1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (busy)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: present ? Colors.white : Colors.black,
                        ),
                      )
                    else if (present)
                      const Icon(Icons.check, color: Colors.white, size: 16),
                    if (busy || present) const SizedBox(width: 6),
                    Text(
                      'Présent',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: present ? Colors.white : const Color(0xFF111111),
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

class _WideButton extends StatelessWidget {
  const _WideButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.busy = false,
  });
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 56,
    child: ElevatedButton(
      onPressed: busy ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: const Color(0xFFE0E0E0),
        shape: const StadiumBorder(),
        elevation: 0,
      ),
      child: busy
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
            )
          : Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: MuscFonts.text,
              ),
            ),
    ),
  );
}
