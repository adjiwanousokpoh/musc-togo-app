import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/club_event.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return SafeArea(
      child: StreamBuilder<List<ClubEvent>>(
        stream: ref.watch(eventRepositoryProvider).watchUpcoming(profile),
        builder: (context, snapshot) {
          final events = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
            children: [
              const Text(
                'Événements',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
              if (events.isNotEmpty)
                ...events.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _EventCard(event: e),
                    ))
              else
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.event_rounded, size: 64, color: Color(0xFFCCCCCC)),
                        SizedBox(height: 16),
                        Text(
                          'Aucun événement à venir',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Les prochaines activités du club apparaîtront ici.',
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

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  final ClubEvent event;

  String get _typeLabel => switch (event.type) {
        EventType.screening => 'Projection',
        EventType.outing => 'Sortie',
        EventType.meeting => 'Réunion',
        EventType.generalAssembly => 'AG',
        EventType.social => 'Rencontre',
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
    final dateStr = DateFormat('EEEE d MMMM', 'fr_FR').format(event.startsAt);
    final capitalized = dateStr[0].toUpperCase() + dateStr.substring(1);
    final timeStr = DateFormat('HH:mm').format(event.startsAt);

    return Container(
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFC4161C),
                ),
                alignment: Alignment.center,
                child: Icon(_typeIcon, size: 22, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _typeLabel,
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (event.description != null && event.description!.isNotEmpty) ...[
            Text(
              event.description!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, height: 1.4, color: Colors.white.withValues(alpha: 0.85), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16, color: Colors.white.withValues(alpha: 0.6)),
              const SizedBox(width: 6),
              Text(
                '$capitalized à $timeStr',
                style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75), fontFamily: MuscFonts.text),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: Colors.white.withValues(alpha: 0.6)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.location,
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75), fontFamily: MuscFonts.text),
                ),
              ),
              if (!event.isFree)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: MuscColors.yellow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${event.priceXof} FCFA',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: Container(
              decoration: BoxDecoration(
                color: MuscColors.yellow,
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Je viens',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
