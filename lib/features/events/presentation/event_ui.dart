import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/backend/backend_exception.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';

/// L'événement à jour (annulation, modification) ; repli sur [fallback].
final eventLiveProvider = StreamProvider.autoDispose.family<ClubEvent?, String>(
  (ref, id) => ref.watch(eventRepositoryProvider).watchEvent(id),
);

final attendanceOverviewProvider = StreamProvider.autoDispose<AttendanceOverview>(
  (ref) {
    ref.watch(currentUserProvider.select((u) => u.value?.uid));
    return ref.watch(eventRepositoryProvider).watchAttendanceOverview();
  },
);

final attendeesWithStatusProvider = StreamProvider.autoDispose
    .family<List<AttendeeWithStatus>, String>(
      (ref, eventId) =>
          ref.watch(eventRepositoryProvider).watchAttendeesWithStatus(eventId),
    );

String eventTypeLabel(EventType type) => switch (type) {
  EventType.screening => 'Projection',
  EventType.outing => 'Sortie',
  EventType.meeting => 'Réunion',
  EventType.generalAssembly => 'Assemblée générale',
  EventType.social => 'Action sociale',
};

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// « Sam. 27 déc., 16:00 »
String eventDateTime(DateTime dt) =>
    _capitalize(DateFormat('EEE d MMM., HH:mm', 'fr_FR').format(dt.toLocal()));

/// « Sam. 27 déc. »
String eventDay(DateTime dt) =>
    _capitalize(DateFormat('EEE d MMM.', 'fr_FR').format(dt.toLocal()));

/// « 21 déc. »
String eventShortDay(DateTime dt) =>
    DateFormat('d MMM.', 'fr_FR').format(dt.toLocal());

/// « Décembre 2026 »
String eventMonth(DateTime dt) =>
    _capitalize(DateFormat('MMMM y', 'fr_FR').format(dt.toLocal()));

String attendeesLabel(int count) =>
    count == 1 ? '1 membre vient' : '$count membres viennent';

/// Pastille pleine (badge sur photo ou en ligne).
class EventBadge extends StatelessWidget {
  const EventBadge({
    super.key,
    required this.label,
    required this.background,
    this.foreground = Colors.white,
  });

  const EventBadge.going({super.key})
    : label = 'Tu viens',
      background = MuscColors.green,
      foreground = Colors.white;

  const EventBadge.published({super.key})
    : label = 'Publiée',
      background = MuscColors.green,
      foreground = Colors.white;

  const EventBadge.cancelled({super.key})
    : label = 'Annulé',
      background = MuscColors.red,
      foreground = Colors.white;

  const EventBadge.fresh({super.key})
    : label = 'Nouveau',
      background = MuscColors.yellow,
      foreground = Colors.black;

  const EventBadge.attended({super.key})
    : label = 'Tu y étais',
      background = MuscColors.green,
      foreground = Colors.white;

  const EventBadge.finished({super.key})
    : label = 'Terminé',
      background = const Color(0xFFEDEDED),
      foreground = const Color(0xFF111111);

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: foreground,
        fontFamily: MuscFonts.text,
      ),
    ),
  );
}

/// Pastille translucide posée sur une photo.
class GlassChip extends StatelessWidget {
  const GlassChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 32,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        color: Colors.white,
        fontFamily: MuscFonts.text,
      ),
    ),
  );
}

/// Bouton rond noir (retour, options) posé sur la photo de l'événement.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.label,
    this.glass = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final bool glass;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: glass ? Colors.white.withValues(alpha: 0.35) : Colors.black,
          border: glass
              ? Border.all(color: Colors.white.withValues(alpha: 0.5))
              : null,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    ),
  );
}

void showEventSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? MuscColors.redDark : MuscColors.black,
    ),
  );
}

/// Message lisible d'une erreur du back-end.
String eventErrorMessage(Object error) => error is BackendException
    ? error.message
    : 'Une erreur est survenue. Réessaie plus tard.';
