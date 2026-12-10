import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../domain/football_match.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  bool _syncing = true;
  bool _syncFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  Future<void> _sync() async {
    if (mounted) setState(() => _syncing = true);
    try {
      await ref.read(matchRepositoryProvider).syncMatches();
      if (mounted) {
        setState(() {
          _syncFailed = false;
          _syncing = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _syncFailed = true;
          _syncing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<FootballMatch>>(
        stream: ref.watch(matchRepositoryProvider).watchMatches(),
        builder: (context, snapshot) {
          final matches = snapshot.data ?? [];
          final upcoming = matches.where((m) => m.status == MatchStatus.scheduled || m.status == MatchStatus.live || m.status == MatchStatus.postponed).toList()
            ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt));
          final past = matches.where((m) => m.status == MatchStatus.finished).toList()
            ..sort((a, b) => b.kickoffAt.compareTo(a.kickoffAt));

          return RefreshIndicator(
            onRefresh: _sync,
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
            children: [
              const Text(
                'Matchs',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              const SizedBox(height: 24),
              if (_syncFailed && matches.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('Résultats enregistrés affichés. Actualisation impossible pour le moment.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF777777), fontFamily: MuscFonts.text)),
                ),
              if ((_syncing && matches.isEmpty) || (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData))
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if ((snapshot.hasError || _syncFailed) && matches.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(children: [
                    const Text('Impossible de charger les matchs. Vérifie ta connexion puis réessaie.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                    const SizedBox(height: 12),
                    TextButton(onPressed: _sync, child: const Text('Réessayer')),
                  ]),
                ),
              if (upcoming.isNotEmpty) ...[
                const Text(
                  'À venir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 12),
                ...upcoming.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => context.push(Routes.matchDetail, extra: m),
                        child: _UpcomingMatchCard(match: m),
                      ),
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
                      child: GestureDetector(
                        onTap: () => context.push(Routes.matchDetail, extra: m),
                        child: _ResultMatchCard(match: m),
                      ),
                    )),
              ],
              if (snapshot.hasData && matches.isEmpty && !_syncing && !_syncFailed)
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.sports_soccer_rounded, size: 64, color: Color(0xFFCCCCCC)),
                        SizedBox(height: 16),
                        Text(
                          "Aucun match programmé pour l'instant.",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ));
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
    final kickoffAtLome = match.kickoffAt.toUtc();
    final dateStr = DateFormat('EEEE d MMMM', 'fr_FR').format(kickoffAtLome);
    final timeStr = DateFormat('HH:mm').format(kickoffAtLome);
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
          if (match.status == MatchStatus.postponed) ...[
            const SizedBox(height: 6),
            const Text('REPORTÉ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFF5E400), fontFamily: MuscFonts.text)),
          ],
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
    final dateStr = DateFormat('d MMM yyyy', 'fr_FR').format(match.kickoffAt.toUtc());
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
