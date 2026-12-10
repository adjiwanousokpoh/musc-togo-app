import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/football_match.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: StreamBuilder<List<FootballMatch>>(
        stream: ref.watch(matchRepositoryProvider).watchMatches(),
        builder: (context, snapshot) {
          final matches = snapshot.data ?? [];
          final upcoming = matches.where((m) => m.status == MatchStatus.scheduled || m.status == MatchStatus.live).toList()
            ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt));
          final past = matches.where((m) => m.status == MatchStatus.finished).toList()
            ..sort((a, b) => b.kickoffAt.compareTo(a.kickoffAt));

          return ListView(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
            children: [
              const Text(
                'Matchs',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
              if (upcoming.isNotEmpty) ...[
                const Text(
                  'À venir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 12),
                ...upcoming.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _UpcomingMatchCard(match: m),
                    )),
                const SizedBox(height: 24),
              ],
              if (past.isNotEmpty) ...[
                const Text(
                  'Résultats',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 12),
                ...past.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ResultMatchCard(match: m),
                    )),
              ],
              if (matches.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.sports_soccer_rounded, size: 64, color: Color(0xFFCCCCCC)),
                        SizedBox(height: 16),
                        Text(
                          'Aucun match pour le moment',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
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

class _UpcomingMatchCard extends StatelessWidget {
  const _UpcomingMatchCard({required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE d MMMM', 'fr_FR').format(match.kickoffAt);
    final timeStr = DateFormat('HH:mm').format(match.kickoffAt);
    final isLive = match.status == MatchStatus.live;

    return Container(
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            match.competition,
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _ShieldIcon(size: 48),
                    const SizedBox(height: 8),
                    Text(
                      match.home ? 'Man United' : match.opponent,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: Column(
                  children: [
                    if (isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: MuscColors.red, borderRadius: BorderRadius.circular(8)),
                        child: const Text('EN DIRECT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                      )
                    else
                      Text(timeStr, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                    const SizedBox(height: 4),
                    const Text('VS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _ShieldIcon(size: 48),
                    const SizedBox(height: 8),
                    Text(
                      match.home ? match.opponent : 'Man United',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!isLive)
            Text(
              dateStr,
              style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6), fontFamily: MuscFonts.text),
            ),
        ],
      ),
    );
  }
}

class _ResultMatchCard extends StatelessWidget {
  const _ResultMatchCard({required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('d MMM yyyy', 'fr_FR').format(match.kickoffAt);
    final gf = match.goalsFor ?? 0;
    final ga = match.goalsAgainst ?? 0;
    final result = gf > ga ? 'V' : (gf < ga ? 'D' : 'N');
    final resultColor = gf > ga ? MuscColors.green : (gf < ga ? MuscColors.red : const Color(0xFF999999));

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: resultColor.withValues(alpha: 0.15),
            ),
            alignment: Alignment.center,
            child: Text(result, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: resultColor, fontFamily: MuscFonts.text)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  match.home ? 'Man United vs ${match.opponent}' : '${match.opponent} vs Man United',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 2),
                Text(
                  '${match.competition} · $dateStr',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF999999), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
          Text(
            '$gf - $ga',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  const _ShieldIcon({this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.1),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.shield_outlined, size: size * 0.55, color: Colors.white.withValues(alpha: 0.75)),
    );
  }
}
