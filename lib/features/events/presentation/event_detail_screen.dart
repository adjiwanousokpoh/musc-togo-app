import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';

final _isRegisteredProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, eventId) =>
      ref.watch(eventRepositoryProvider).watchIsRegistered(eventId),
);
final _attendeeSummaryProvider = StreamProvider.autoDispose
    .family<EventAttendeeSummary, String>(
      (ref, eventId) =>
          ref.watch(eventRepositoryProvider).watchAttendeeSummary(eventId),
    );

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            registered
                ? 'Ta participation est annulée.'
                : 'C\'est noté, tu es inscrit !',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: registered ? MuscColors.black : MuscColors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: MuscColors.redDark,
        ),
      );
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final dateLabel = _buildDateLabel(event.startsAt, event.location);
    final isPast = event.startsAt.isBefore(DateTime.now());
    final cancelled = false; // TODO: ajouter champ `cancelled` au modèle

    final registrationAsync = ref.watch(_isRegisteredProvider(event.id));
    final registered = _registeredOverride ?? registrationAsync.value ?? false;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              _ImageHeader(event: event),
              Transform.translate(
                offset: const Offset(0, -36),
                child: _ContentPanel(
                  event: event,
                  dateLabel: dateLabel,
                  cancelled: cancelled,
                ),
              ),
              const SizedBox(height: 104),
            ],
          ),
          Positioned(
            top: 48,
            left: 24,
            child: _GlassButton(
              icon: Icons.chevron_left,
              onTap: () => context.pop(),
            ),
          ),
          Positioned(
            top: 48,
            right: 24,
            child: _GlassButton(icon: Icons.more_vert, onTap: () {}),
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

  static String _buildDateLabel(DateTime dt, String location) {
    final raw = DateFormat('EEE. d MMM., HH:mm', 'fr_FR').format(dt);
    return '${raw[0].toUpperCase()}${raw.substring(1)} · $location';
  }
}

// ── Event Manage Screen (bureau) ──────────────────────────────────────────────

class EventManageScreen extends ConsumerStatefulWidget {
  const EventManageScreen({super.key, required this.event});
  final ClubEvent event;

  @override
  ConsumerState<EventManageScreen> createState() => _EventManageScreenState();
}

class _EventManageScreenState extends ConsumerState<EventManageScreen> {
  Future<void> _cancelEvent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler cet événement ?'),
        content: const Text(
          'Un motif est demandé. Les inscrits seront prévenus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Annuler l\'événement'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(eventRepositoryProvider).deleteEvent(widget.event.id);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final dateLabel = _shortDate(event.startsAt);

    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder(
        stream: ref.watch(eventRepositoryProvider).watchAttendees(event.id),
        builder: (context, snapshot) {
          final attendees = snapshot.data ?? [];
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _ManageImageHeader(
                event: event,
                onBack: () => context.pop(),
                onEdit: () => context.push(Routes.eventForm, extra: event),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: MuscColors.green,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Publiée',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF111111),
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: MuscFonts.text,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _ManageStat(
                          value: '${attendees.length}',
                          label: 'inscrits',
                          color: const Color(0xFFF7EF7A),
                        ),
                        const SizedBox(width: 10),
                        const _ManageStat(
                          value: '—',
                          label: 'présents',
                          color: Color(0xFFCFF0D9),
                        ),
                        const SizedBox(width: 10),
                        const _ManageStat(
                          value: '0 %',
                          label: 'collecte',
                          color: Color(0xFFFFD3D5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pointage du jour J',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111111),
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                        if (attendees.isNotEmpty)
                          Text(
                            'Voir les ${attendees.length}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF555555),
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (attendees.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Aucun inscrit pour le moment.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF555555),
                          ),
                        ),
                      )
                    else
                      ...attendees.map((user) => _AttendeeRow(user: user)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MuscColors.yellow,
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Relancer les inscrits',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Publier une annonce',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: _cancelEvent,
                        child: const Text(
                          'Annuler l\'événement',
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
                    const SizedBox(height: 4),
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _shortDate(DateTime dt) {
    final raw = DateFormat('EEE. d MMM., HH:mm', 'fr_FR').format(dt);
    return '${raw[0].toUpperCase()}${raw.substring(1)}';
  }
}

class _ManageStat extends StatelessWidget {
  const _ManageStat({
    required this.value,
    required this.label,
    required this.color,
  });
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

class _AttendeeRow extends StatefulWidget {
  const _AttendeeRow({required this.user});
  final dynamic user;

  @override
  State<_AttendeeRow> createState() => _AttendeeRowState();
}

class _AttendeeRowState extends State<_AttendeeRow> {
  bool _present = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.user.fullName as String? ?? '?';
    final initials = name.isNotEmpty
        ? name
              .split(' ')
              .take(2)
              .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
              .join()
        : '?';
    final photoUrl = widget.user.photoUrl as String?;

    return SizedBox(
      height: 60,
      child: Row(
        children: [
          ClubAvatar(
            photoUrl: photoUrl,
            initials: initials,
            size: 44,
            backgroundColor: MuscColors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _present = !_present),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _present ? MuscColors.green : const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  if (_present) ...[
                    const Icon(Icons.check, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    'Présent',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _present ? Colors.white : const Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Manage image header ───────────────────────────────────────────────────────

class _ManageImageHeader extends StatelessWidget {
  const _ManageImageHeader({
    required this.event,
    required this.onBack,
    required this.onEdit,
  });
  final ClubEvent event;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClubNetworkImage(
          url: event.imageUrl,
          width: double.infinity,
          height: 260,
        ),
        Positioned(
          top: 48,
          left: 24,
          child: _GlassButton(icon: Icons.chevron_left, onTap: onBack),
        ),
        Positioned(
          top: 48,
          right: 24,
          child: _GlassButton(icon: Icons.edit_outlined, onTap: onEdit),
        ),
      ],
    );
  }
}

// ── Image header ──────────────────────────────────────────────────────────────

class _ImageHeader extends StatelessWidget {
  const _ImageHeader({required this.event});
  final ClubEvent event;

  @override
  Widget build(BuildContext context) {
    return ClubNetworkImage(
      url: event.imageUrl,
      width: double.infinity,
      height: 340,
    );
  }
}

// ── Glass button ──────────────────────────────────────────────────────────────

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.35),
          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

// ── Content panel ─────────────────────────────────────────────────────────────

class _ContentPanel extends StatelessWidget {
  const _ContentPanel({
    required this.event,
    required this.dateLabel,
    required this.cancelled,
  });
  final ClubEvent event;
  final String dateLabel;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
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
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
            ],
          ),
          if (cancelled) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE3E4),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: MuscColors.red,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Événement annulé par le bureau. ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF5A0A0E),
                            ),
                          ),
                          TextSpan(
                            text: 'Une nouvelle date sera proposée.',
                            style: TextStyle(color: Color(0xFF5A0A0E)),
                          ),
                        ],
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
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
            const SizedBox(height: 10),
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
          _ParticipantsBlock(eventId: event.id),
        ],
      ),
    );
  }
}

// ── Participants block ────────────────────────────────────────────────────────

class _ParticipantsBlock extends ConsumerWidget {
  const _ParticipantsBlock({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(_attendeeSummaryProvider(eventId));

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
            child: summary.when(
              data: (value) => Row(
                children: [
                  _AvatarStack(attendees: value.previews),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${value.count} ${value.count == 1 ? 'membre vient' : 'membres viennent'}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF111111),
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ),
                  Container(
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
                      style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
                    ),
                  ),
                ],
              ),
              error: (_, __) => Row(
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 36,
                    color: Color(0xFF555555),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Impossible de charger les inscrits.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Réessayer',
                    onPressed: () =>
                        ref.invalidate(_attendeeSummaryProvider(eventId)),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
          ),
          _MapPlaceholder(),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.attendees});

  final List<EventAttendeePreview> attendees;

  @override
  Widget build(BuildContext context) {
    final visible = attendees.take(3).toList();
    if (visible.isEmpty) return const SizedBox(width: 36, height: 36);
    final colors = [MuscColors.red, MuscColors.green, const Color(0xFF555555)];
    return SizedBox(
      width: 36 + (visible.length - 1) * 28.0,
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
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: const Color(0xFFDCE2DC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: MuscColors.red.withValues(alpha: 0.35),
                blurRadius: 0,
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
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          if (registered) ...[
            GestureDetector(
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
            const SizedBox(width: 16),
          ],
          Expanded(
            child: SizedBox(
              height: 60,
              child: ElevatedButton(
                onPressed: working ? null : onToggle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: registered
                      ? MuscColors.green
                      : MuscColors.yellow,
                  foregroundColor: registered ? Colors.white : Colors.black,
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
