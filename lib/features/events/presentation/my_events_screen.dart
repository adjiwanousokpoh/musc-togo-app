import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';

class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
                    child: const Icon(Icons.chevron_left, color: Colors.white, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Mes événements',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats
                Row(
                  children: const [
                    _StatTile(value: '14', label: 'présences en 2026', color: Color(0xFFFFF8C2)),
                    SizedBox(width: 12),
                    _StatTile(value: '82 %', label: 'de taux de présence', color: Color(0xFFE3F3EA)),
                  ],
                ),
                const SizedBox(height: 16),

                // À venir
                const _SectionTitle('À venir'),
                const SizedBox(height: 8),
                _EventRow(
                  month: 'déc.',
                  day: '13',
                  title: 'Projection Man United – [Équipe]',
                  subtitle: 'Sam. 17 h | [lieu]',
                  status: _EventStatus.registered,
                ),
                const SizedBox(height: 16),

                // Passés
                const _SectionTitle('Passés'),
                const SizedBox(height: 8),
                _EventRow(
                  month: 'déc.',
                  day: '6',
                  title: 'Projection du samedi',
                  subtitle: '[lieu]',
                  status: _EventStatus.present,
                ),
                const SizedBox(height: 8),
                _EventRow(
                  month: 'nov.',
                  day: '29',
                  title: 'Réunion mensuelle',
                  subtitle: 'Siège du club',
                  status: _EventStatus.present,
                ),
                const SizedBox(height: 8),
                _EventRow(
                  month: 'nov.',
                  day: '22',
                  title: 'Action sociale à l\'orphelinat',
                  subtitle: 'Lomé',
                  status: _EventStatus.absent,
                ),
                const SizedBox(height: 8),
                _EventRow(
                  month: 'nov.',
                  day: '15',
                  title: 'Sortie plage du club',
                  subtitle: '[plage]',
                  status: _EventStatus.present,
                ),
                const SizedBox(height: 16),
                const Text(
                  '« Présent » vient du pointage fait par le bureau le jour de l\'événement.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _EventStatus { registered, present, absent }

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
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
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF111111),
        fontFamily: MuscFonts.text,
      ),
    ),
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.month,
    required this.day,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String month;
  final String day;
  final String title;
  final String subtitle;
  final _EventStatus status;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(month, style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                  Text(
                    day,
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
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _StatusChip(status: status),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final _EventStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      _EventStatus.registered => (const Color(0xFFFFF8C2), Colors.black, 'Inscrit'),
      _EventStatus.present => (const Color(0xFFE3F3EA), const Color(0xFF00703C), 'Présent'),
      _EventStatus.absent => (const Color(0xFFF4F4F4), const Color(0xFF555555), 'Absent'),
    };
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: fg,
          fontFamily: MuscFonts.text,
        ),
      ),
    );
  }
}
