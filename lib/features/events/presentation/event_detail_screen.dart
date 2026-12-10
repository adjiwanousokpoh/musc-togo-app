import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/club_event.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.event});
  final ClubEvent event;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  bool _working = false;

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(registered ? 'Ta participation est annulée.' : 'C’est noté, tu es inscrit !'),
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

  Future<void> _deleteEvent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet événement ?'),
        content: Text('« ${widget.event.title} » sera supprimé.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Garder')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(eventRepositoryProvider).deleteEvent(widget.event.id);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final profile = ref.watch(profileProvider);
    final canManage = profile.canManageClub;
    final registration = ref.watch(
      StreamProvider.autoDispose((ref) => ref.watch(eventRepositoryProvider).watchIsRegistered(event.id)),
    );
    final registered = registration.value ?? false;
    final date = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(event.startsAt);
    final dateLabel = '${date[0].toUpperCase()}${date.substring(1)} à ${DateFormat('HH:mm').format(event.startsAt)}';
    final isPast = event.startsAt.isBefore(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 170,
            backgroundColor: MuscColors.black,
            actions: [
              if (canManage) ...[
                IconButton(
                  tooltip: 'Modifier',
                  onPressed: () => context.push(Routes.eventForm, extra: event),
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: _deleteEvent,
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: const Center(child: Icon(Icons.event_rounded, size: 58, color: MuscColors.yellow)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList.list(
              children: [
                _EventInfo(icon: Icons.calendar_month_outlined, text: dateLabel),
                const SizedBox(height: 14),
                _EventInfo(icon: Icons.location_on_outlined, text: event.location),
                const SizedBox(height: 14),
                _EventInfo(icon: Icons.category_outlined, text: _typeName(event.type)),
                if (event.capacity > 0) ...[
                  const SizedBox(height: 14),
                  _EventInfo(icon: Icons.people_outline, text: '${event.capacity} places'),
                ],
                if (!event.isFree) ...[
                  const SizedBox(height: 14),
                  _EventInfo(icon: Icons.payments_outlined, text: '${event.priceXof} FCFA'),
                ],
                if (event.description?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 26),
                  const Text('À propos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(event.description!, style: const TextStyle(fontSize: 15, height: 1.5)),
                ],
                if (canManage) ...[const SizedBox(height: 30), _AttendeesSection(eventId: event.id)],
                const SizedBox(height: 28),
                if (!isPast && event.isFree)
                  FilledButton(
                    onPressed: _working || registration.isLoading ? null : () => _toggleParticipation(registered),
                    style: FilledButton.styleFrom(
                      backgroundColor: registered ? const Color(0xFFF0F0F0) : MuscColors.yellow,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(54),
                    ),
                    child: _working
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(registered ? 'Annuler ma participation' : 'Je viens'),
                  )
                else if (!isPast)
                  const Text('Pour cet événement payant, contacte le bureau pour confirmer ta participation.'),
                if (isPast) const Text('Cet événement est terminé.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _typeName(EventType type) => switch (type) {
    EventType.screening => 'Projection',
    EventType.outing => 'Sortie',
    EventType.meeting => 'Réunion',
    EventType.generalAssembly => 'Assemblée générale',
    EventType.social => 'Action sociale',
  };
}

class _EventInfo extends StatelessWidget {
  const _EventInfo({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: MuscColors.red),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
    ],
  );
}

class _AttendeesSection extends ConsumerWidget {
  const _AttendeesSection({required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StreamBuilder(
    stream: ref.watch(eventRepositoryProvider).watchAttendees(eventId),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Text('Impossible de charger les participants.');
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final attendees = snapshot.data!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Participants (${attendees.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (attendees.isEmpty)
            const Text('Aucun inscrit pour le moment.')
          else
            ...attendees.map(
              (user) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text(user.firstName.isEmpty ? '?' : user.firstName[0].toUpperCase())),
                title: Text(user.fullName),
              ),
            ),
        ],
      );
    },
  );
}
