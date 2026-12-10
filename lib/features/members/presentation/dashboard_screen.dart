import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../events/domain/club_event.dart';
import '../../matches/domain/football_match.dart';
import '../../posts/domain/post.dart';
import '../domain/app_user.dart';
import '../domain/profile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) return const SizedBox.shrink();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            _DashboardBody(user: user),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: _BottomTabBar(currentIndex: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        _Header(user: user),
        const SizedBox(height: 16),
        if (_isOverdue(user)) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: _OverdueBanner(),
          ),
          const SizedBox(height: 24),
        ],
        if (profile.hasManagementSpace) ...[
          _GestionSection(profile: profile, ref: ref),
          const SizedBox(height: 24),
        ],
        _MatchesSection(ref: ref),
        const SizedBox(height: 24),
        const _BirthdaySection(),
        const SizedBox(height: 24),
        _EventsSection(ref: ref),
        const SizedBox(height: 24),
        _NewsSection(ref: ref),
      ],
    );
  }

  static bool _isOverdue(AppUser user) {
    if (user.paidUntil == null) return false;
    return user.paidUntil!.isBefore(DateTime.now());
  }
}

// ─────────────────────────────────────── Header

class _Header extends StatelessWidget {
  const _Header({required this.user});
  final AppUser user;

  String get _initials {
    final f = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final l = user.lastName.isNotEmpty ? user.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE d MMMM', 'fr_FR').format(now);
    final capitalized = dateStr[0].toUpperCase() + dateStr.substring(1);

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 48),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.push(Routes.profile),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MuscColors.black,
                border: Border.all(color: MuscColors.yellow, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: MuscFonts.text,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capitalized,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 20, height: 1.2, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                    children: [
                      const TextSpan(text: 'Salut ', style: TextStyle(fontWeight: FontWeight.w300)),
                      TextSpan(text: user.firstName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFEDEDED),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.notifications_outlined, size: 22, color: Color(0xFF111111)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Overdue banner

class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MuscColors.yellow,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.error_outline_rounded, size: 24, color: Colors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cotisation en retard',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ta cotisation est en retard. Règle-la auprès d’un trésorier.',
                      style: TextStyle(fontSize: 16, height: 1.4, color: Colors.black.withValues(alpha: 0.85), fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Voir ma cotisation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Gestion section (bureau / trésorier)

class _GestionSection extends StatelessWidget {
  const _GestionSection({required this.profile, required this.ref});
  final Profile profile;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gestion',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (profile.canManageClub) ...[
                Expanded(child: _GestionCard(label: 'Demandes', count: '—', subtitle: 'adhésions à examiner', onTap: () {})),
                const SizedBox(width: 12),
              ],
              if (profile.canManageTreasury)
                Expanded(child: _GestionCard(label: 'Trésorerie', count: '—', subtitle: 'cotisations ce mois', onTap: () {})),
            ],
          ),
        ],
      ),
    );
  }
}

class _GestionCard extends StatelessWidget {
  const _GestionCard({required this.label, required this.count, required this.subtitle, required this.onTap});
  final String label;
  final String count;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 132),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MuscColors.yellow,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text)),
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEDEDED)),
                  alignment: Alignment.center,
                  child: const Icon(Icons.arrow_outward_rounded, size: 16, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(count, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.1, color: Colors.black, fontFamily: MuscFonts.text)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black, fontFamily: MuscFonts.text)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Matches section

class _MatchesSection extends StatelessWidget {
  const _MatchesSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FootballMatch>>(
      stream: ref.watch(matchRepositoryProvider).watchMatches(),
      builder: (context, snapshot) {
        final matches = snapshot.data ?? [];
        final upcoming = matches.where((m) => m.status == MatchStatus.scheduled).toList()
          ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt));
        if (upcoming.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              _SectionHeader(title: 'Prochains matchs', onSeeAll: () {}),
              const SizedBox(height: 12),
              ...upcoming.take(2).map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _MatchCard(match: m),
                  )),
            ],
          ),
        );
      },
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});
  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('E. d MMM.', 'fr_FR').format(match.kickoffAt);
    final timeStr = DateFormat('HH:mm').format(match.kickoffAt);

    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              match.home ? 'Man United' : match.opponent,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
            ),
          ),
          const SizedBox(width: 6),
          _ShieldIcon(),
          const SizedBox(width: 6),
          SizedBox(
            width: 80,
            child: Column(
              children: [
                Text(dateStr, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85), fontFamily: MuscFonts.text)),
                Text(timeStr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _ShieldIcon(),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              match.home ? match.opponent : 'Man United',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.1),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.shield_outlined, size: 20, color: Colors.white.withValues(alpha: 0.75)),
    );
  }
}

// ─────────────────────────────────────── Birthday section

class _BirthdaySection extends StatelessWidget {
  const _BirthdaySection();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Anniversaires'),
          const SizedBox(height: 12),
          _WeekCalendar(now: now),
          const SizedBox(height: 12),
          _NoBirthdayCard(),
        ],
      ),
    );
  }
}

class _WeekCalendar extends StatelessWidget {
  const _WeekCalendar({required this.now});
  final DateTime now;

  static const _dayNames = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

  @override
  Widget build(BuildContext context) {
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final day = monday.add(Duration(days: i));
        final isToday = day.day == now.day && day.month == now.month && day.year == now.year;
        return Container(
          width: 44,
          height: 72,
          decoration: BoxDecoration(
            color: isToday ? MuscColors.yellow : const Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _dayNames[i],
                style: TextStyle(
                  fontSize: 13,
                  color: isToday ? Colors.black : const Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isToday ? Colors.black : const Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
              const SizedBox(height: 4),
              const SizedBox(width: 6, height: 6),
            ],
          ),
        );
      }),
    );
  }
}

class _NoBirthdayCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.22), width: 1.5, strokeAlign: BorderSide.strokeAlignInside),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEDEDED)),
            alignment: Alignment.center,
            child: const Icon(Icons.cake_outlined, size: 20, color: Color(0xFF111111)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pas d’anniversaire aujourd’hui',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                ),
                SizedBox(height: 2),
                Text(
                  'Les anniversaires s’afficheront ici',
                  style: TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Events section

class _EventsSection extends StatelessWidget {
  const _EventsSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClubEvent>>(
      stream: ref.watch(eventRepositoryProvider).watchUpcoming(ref.watch(profileProvider)),
      builder: (context, snapshot) {
        final events = snapshot.data ?? [];
        if (events.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              _SectionHeader(title: 'Prochaines activités', onSeeAll: () {}),
              const SizedBox(height: 16),
              ...events.take(2).map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _EventCard(event: e),
                  )),
            ],
          ),
        );
      },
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

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('E. d MMM. à HH:mm', 'fr_FR').format(event.startsAt);

    return Container(
      decoration: BoxDecoration(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFC4161C)),
                alignment: Alignment.center,
                child: const Text('BU', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Le bureau', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                    const SizedBox(height: 2),
                    Text(_typeLabel, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75), fontFamily: MuscFonts.text)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: const TextStyle(fontSize: 16, height: 1.45, color: Colors.white, fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 4),
          Text(
            '$dateStr • ${event.location}',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75), fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 12),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 20),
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
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── News section

class _NewsSection extends StatelessWidget {
  const _NewsSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Post>>(
      stream: ref.watch(postRepositoryProvider).watchPosts(ref.watch(profileProvider)),
      builder: (context, snapshot) {
        final posts = snapshot.data ?? [];
        if (posts.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              _SectionHeader(title: 'Actus du club', onSeeAll: () {}),
              const SizedBox(height: 16),
              ...posts.take(2).map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _NewsCard(post: p),
                  )),
            ],
          ),
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.post});
  final Post post;

  String get _timeAgo {
    final diff = DateTime.now().difference(post.publishedAt);
    if (diff.inDays > 0) return 'Il y a ${diff.inDays} j';
    if (diff.inHours > 0) return 'Il y a ${diff.inHours} h';
    return 'À l’instant';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: const Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.newspaper_rounded, size: 40, color: Color(0xFF999999)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 128,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${post.pinned ? "Épinglé" : "Annonce"} | $_timeAgo',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 6),
                Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      'Voir plus',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MuscColors.redDark, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, size: 16, color: MuscColors.redDark),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────── Section header

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Text(
                'Tout voir',
                style: TextStyle(
                  fontSize: 16,
                  decoration: TextDecoration.underline,
                  color: Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Bottom tab bar

class _BottomTabBar extends StatelessWidget {
  const _BottomTabBar({required this.currentIndex});
  final int currentIndex;

  static const _labels = ['Accueil', 'Actus', 'Matchs', 'Événements', 'Carte'];
  static const _icons = [
    Icons.home_rounded,
    Icons.article_outlined,
    Icons.sports_soccer_rounded,
    Icons.event_rounded,
    Icons.badge_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(38),
        boxShadow: [BoxShadow(color: const Color(0xFF280004).withValues(alpha: 0.45), blurRadius: 32, offset: const Offset(0, 12))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(5, (i) {
          final isActive = i == currentIndex;
          return GestureDetector(
            onTap: () {},
            child: Semantics(
              label: _labels[i],
              selected: isActive,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? Colors.black : Colors.white.withValues(alpha: 0.16),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _icons[i],
                  size: 24,
                  color: isActive ? MuscColors.yellow : Colors.white,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
