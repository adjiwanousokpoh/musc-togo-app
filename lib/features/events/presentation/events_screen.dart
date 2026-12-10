import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/club_event.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final canManage = profile.canManageClub;
    final repository = ref.watch(eventRepositoryProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.eventForm),
              backgroundColor: MuscColors.yellow,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Créer un événement'),
            )
          : null,
      body: SafeArea(
        child: StreamBuilder<List<ClubEvent>>(
          stream: canManage ? repository.watchAll() : repository.watchUpcoming(profile),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Les événements ne sont pas disponibles pour le moment.'),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => ref.invalidate(eventRepositoryProvider),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final events = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
              children: [
                const Text(
                  'Événements',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
                const SizedBox(height: 24),
                if (events.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 64),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.event_rounded, size: 64, color: Color(0xFFCCCCCC)),
                          SizedBox(height: 16),
                          Text(
                            canManage ? 'Aucun événement pour le moment' : 'Aucun événement à venir',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF555555),
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            canManage
                                ? 'Crée le premier événement du club.'
                                : 'Les prochaines activités du club apparaîtront ici.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF999999), fontFamily: MuscFonts.text),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...events.map(
                    (event) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _EventCard(
                        event: event,
                        onTap: () => context.push(Routes.eventDetail, extra: event),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onTap});
  final ClubEvent event;
  final VoidCallback onTap;

  String get _typeLabel => switch (event.type) {
    EventType.screening => 'Projection',
    EventType.outing => 'Sortie',
    EventType.meeting => 'Réunion',
    EventType.generalAssembly => 'Assemblée générale',
    EventType.social => 'Action sociale',
  };

  IconData get _typeIcon => switch (event.type) {
    EventType.screening => Icons.tv_rounded,
    EventType.outing => Icons.directions_walk_rounded,
    EventType.meeting => Icons.groups_rounded,
    EventType.generalAssembly => Icons.gavel_rounded,
    EventType.social => Icons.celebration_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEEE d MMMM', 'fr_FR').format(event.startsAt);
    final dateLabel = '${date[0].toUpperCase()}${date.substring(1)} à ${DateFormat('HH:mm').format(event.startsAt)}';
    return Material(
      color: MuscColors.black,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: MuscColors.red,
                    child: Icon(_typeIcon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _typeLabel,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.65),
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (event.description?.isNotEmpty ?? false) ...[
                const SizedBox(height: 14),
                Text(
                  event.description!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.85),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _CardInfo(icon: Icons.calendar_today_rounded, label: dateLabel),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _CardInfo(icon: Icons.location_on_outlined, label: event.location),
                  ),
                  if (!event.isFree) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${event.priceXof} FCFA',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MuscColors.yellow),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(Icons.arrow_forward_rounded, size: 18, color: MuscColors.yellow),
                  SizedBox(width: 6),
                  Text(
                    'Voir l’événement',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: MuscColors.yellow,
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardInfo extends StatelessWidget {
  const _CardInfo({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.6)),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8), fontFamily: MuscFonts.text),
        ),
      ),
    ],
  );
}
