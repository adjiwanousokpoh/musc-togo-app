import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/event_repository.dart';

final myEventsProvider = StreamProvider.autoDispose.family<List<MyEventEntry>, String>(
  (ref, userId) => ref.watch(eventRepositoryProvider).watchMyEvents(userId),
);

class MyEventsScreen extends ConsumerWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(currentUidProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: auth.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => const _MessageState(message: 'Impossible de vérifier ta connexion.'),
          data: (userId) => userId == null
              ? const _MessageState(message: 'Connecte-toi pour consulter tes événements.')
              : _MyEventsContent(userId: userId),
        ),
      ),
    );
  }
}

class _MyEventsContent extends ConsumerWidget {
  const _MyEventsContent({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myEventsProvider(userId));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: Row(
            children: [
              IconButton.filled(
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 8),
              const Text(
                'Mes événements',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Tes événements ne sont pas disponibles pour le moment.', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => ref.invalidate(myEventsProvider(userId)),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
            data: (entries) => _EventsList(entries: entries),
          ),
        ),
      ],
    );
  }
}

class _EventsList extends StatelessWidget {
  const _EventsList({required this.entries});
  final List<MyEventEntry> entries;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = entries.where((entry) => entry.event.startsAt.isAfter(now)).toList()
      ..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));
    final past = entries.where((entry) => !entry.event.startsAt.isAfter(now)).toList()
      ..sort((a, b) => b.event.startsAt.compareTo(a.event.startsAt));
    final completed = past.where((entry) => entry.status != EventAttendanceStatus.waiting).toList();
    final presentThisYear = entries
        .where((entry) => entry.status == EventAttendanceStatus.present && entry.event.startsAt.year == now.year)
        .length;
    final attendanceRate = completed.isEmpty
        ? 0
        : (past.where((entry) => entry.status == EventAttendanceStatus.present).length * 100 ~/ completed.length);

    if (entries.isEmpty) {
      return const _MessageState(message: 'Tu n’es inscrit à aucun événement pour le moment.');
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 32 + MediaQuery.of(context).padding.bottom),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                value: '$presentThisYear',
                label: 'présences en ${now.year}',
                color: const Color(0xFFFFF8C2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                value: '$attendanceRate %',
                label: 'de présence sur les événements passés',
                color: const Color(0xFFE3F3EA),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle('À venir'),
        const SizedBox(height: 8),
        if (upcoming.isEmpty)
          const _InlineEmpty(message: 'Aucune participation à venir.')
        else
          ...upcoming.map((entry) => _EventRow(entry: entry)),
        const SizedBox(height: 24),
        const _SectionTitle('Passés'),
        const SizedBox(height: 8),
        if (past.isEmpty)
          const _InlineEmpty(message: 'Tes événements passés apparaîtront ici.')
        else
          ...past.map((entry) => _EventRow(entry: entry)),
        const SizedBox(height: 16),
        const Text(
          'Les mentions « Présent » et « Absent » viennent du pointage effectué par le bureau.',
          style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
        ),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.entry});
  final MyEventEntry entry;

  @override
  Widget build(BuildContext context) {
    final event = entry.event;
    final date = event.startsAt;
    final month = DateFormat('MMM', 'fr_FR').format(date).replaceAll('.', '');
    final time = DateFormat('EEE d MMM · HH:mm', 'fr_FR').format(date);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push(Routes.eventDetail, extra: event),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        month,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
                      Text(
                        '${date.day}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111111),
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111111),
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$time · ${event.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(
                  status: entry.status,
                  isPast: !date.isAfter(DateTime.now()),
                  cancelled: event.isCancelled,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.isPast, this.cancelled = false});
  final EventAttendanceStatus status;
  final bool isPast;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, label) = cancelled
        ? (const Color(0xFFFCE7E7), const Color(0xFF9B1117), 'Annulé')
        : switch (status) {
      EventAttendanceStatus.registered => (const Color(0xFFFFF8C2), Colors.black, isPast ? 'Non pointé' : 'Inscrit'),
      EventAttendanceStatus.waiting => (const Color(0xFFF4F4F4), const Color(0xFF555555), 'En attente'),
      EventAttendanceStatus.present => (const Color(0xFFE3F3EA), const Color(0xFF00703C), 'Présent'),
      EventAttendanceStatus.absent => (const Color(0xFFFCE7E7), const Color(0xFF9B1117), 'Absent'),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: foreground, fontFamily: MuscFonts.text),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111111),
            fontFamily: MuscFonts.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111111),
      fontFamily: MuscFonts.text,
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      message,
      style: const TextStyle(fontSize: 14, color: Color(0xFF777777), fontFamily: MuscFonts.text),
    ),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, color: Color(0xFF555555), fontFamily: MuscFonts.text),
      ),
    ),
  );
}
