import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../domain/football_match.dart';

class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({super.key, required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _MatchAppBar(match: match),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScoreOrCountdown(match: match),
                  const SizedBox(height: 24),
                  _InfoRow(icon: Icons.emoji_events_outlined, label: match.competition),
                  if (match.venue != null && match.venue!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.location_on_outlined, label: match.venue!),
                  ],
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: DateFormat("EEEE d MMMM yyyy 'à' HH:mm", 'fr_FR')
                        .format(match.kickoffAt.toUtc()),
                  ),
                  if (match.status == MatchStatus.postponed) ...[
                    const SizedBox(height: 12),
                    _InfoRow(
                      icon: Icons.warning_amber_rounded,
                      label: 'Match reporté',
                      color: MuscColors.yellow,
                    ),
                  ],
                  const SizedBox(height: 32),
                  const _FanClubSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchAppBar extends StatelessWidget {
  const _MatchAppBar({required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: MuscColors.black,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(color: MuscColors.black),
          padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
          child: Row(
            children: [
              Expanded(child: _TeamBlock(name: match.home ? 'Man United' : match.opponent, isManU: match.home)),
              const SizedBox(width: 16),
              const Text(
                'VS',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF555555), fontFamily: MuscFonts.text),
              ),
              const SizedBox(width: 16),
              Expanded(child: _TeamBlock(name: match.home ? match.opponent : 'Man United', isManU: !match.home)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({required this.name, required this.isManU});
  final String name;
  final bool isManU;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isManU ? MuscColors.red.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.1),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.shield_outlined,
            size: 32,
            color: isManU ? MuscColors.red : Colors.white.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text),
        ),
      ],
    );
  }
}

class _ScoreOrCountdown extends StatelessWidget {
  const _ScoreOrCountdown({required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    if (match.status == MatchStatus.finished) {
      final gf = match.goalsFor ?? 0;
      final ga = match.goalsAgainst ?? 0;
      final result = gf > ga ? 'V' : (gf < ga ? 'D' : 'N');
      final resultColor = gf > ga ? MuscColors.green : (gf < ga ? MuscColors.red : const Color(0xFF999999));
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF4F4F4),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(
              '$gf  –  $ga',
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: resultColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                result == 'V' ? 'Victoire' : (result == 'D' ? 'Défaite' : 'Match nul'),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: resultColor, fontFamily: MuscFonts.text),
              ),
            ),
          ],
        ),
      );
    }

    if (match.status == MatchStatus.live) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: MuscColors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: const Column(
          children: [
            Text(
              'EN DIRECT',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.red, fontFamily: MuscFonts.text),
            ),
            SizedBox(height: 4),
            Text(
              'Le match est en cours',
              style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
          ],
        ),
      );
    }

    final now = DateTime.now().toUtc();
    final diff = match.kickoffAt.difference(now);
    String countdown;
    if (diff.inDays > 0) {
      countdown = 'Dans ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}';
    } else if (diff.inHours > 0) {
      countdown = 'Dans ${diff.inHours} heure${diff.inHours > 1 ? 's' : ''}';
    } else if (diff.inMinutes > 0) {
      countdown = 'Dans ${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''}';
    } else {
      countdown = 'Très bientôt';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(
            countdown,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat("d MMMM · HH:mm", 'fr_FR').format(match.kickoffAt.toUtc()),
            style: const TextStyle(fontSize: 13, color: Color(0xFF777777), fontFamily: MuscFonts.text),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? const Color(0xFF555555);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: c),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 14, color: c, fontFamily: MuscFonts.text)),
        ),
      ],
    );
  }
}

class _FanClubSection extends StatelessWidget {
  const _FanClubSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fan club',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.groups_outlined, size: 40, color: const Color(0xFFCCCCCC)),
              const SizedBox(height: 10),
              const Text(
                'Pas encore de projection organisée pour ce match.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF777777), fontFamily: MuscFonts.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
