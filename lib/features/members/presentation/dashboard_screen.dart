import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../../events/domain/club_event.dart';
import '../../matches/domain/football_match.dart';
import '../../posts/domain/post.dart';
import '../domain/app_user.dart';
import '../domain/profile.dart';

final _dashboardEventRegistrationProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, eventId) => ref.watch(eventRepositoryProvider).watchIsRegistered(eventId),
);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _showCelebration = false;
  bool _checkedBirthday = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null) return const SizedBox.shrink();

    if (!_checkedBirthday && user.birthDate != null) {
      _checkedBirthday = true;
      final now = DateTime.now();
      if (user.birthDate!.month == now.month && user.birthDate!.day == now.day) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _showCelebration = true);
        });
      }
    }

    return Stack(
      children: [
        _DashboardBody(user: user),
        if (_showCelebration)
          _BirthdayCelebrationOverlay(
            userName: user.firstName,
            onDismiss: () => setState(() => _showCelebration = false),
          ),
      ],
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

  bool get _isBirthday {
    if (user.birthDate == null) return false;
    final now = DateTime.now();
    return user.birthDate!.month == now.month && user.birthDate!.day == now.day;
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
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: MuscColors.yellow, width: 2),
              ),
              child: ClubAvatar(
                photoUrl: user.photoUrl,
                initials: _initials,
                size: 48,
                backgroundColor: MuscColors.black,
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
                if (_isBirthday)
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 20, height: 1.2, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                      children: [
                        const TextSpan(text: 'Bon anniv\' ', style: TextStyle(fontWeight: FontWeight.w300)),
                        TextSpan(text: '${user.firstName} !', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  )
                else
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
          GestureDetector(
            onTap: () => context.push(Routes.notifications),
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFEDEDED),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.notifications_outlined, size: 22, color: Color(0xFF111111)),
            ),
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
                      "Ta cotisation est en retard. Regle-la aupres d'un tresorier.",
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
                Expanded(
                  child: StreamBuilder<List<AppUser>>(
                    stream: ref.watch(membershipRepositoryProvider).watchPendingRequests(),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _GestionCard(
                        label: 'Demandes',
                        count: '$count',
                        subtitle: count == 0 ? 'aucune en attente' : 'adhésion${count > 1 ? 's' : ''} à examiner',
                        onTap: () {},
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (profile.canManageTreasury)
                Expanded(
                  child: StreamBuilder<List<AppUser>>(
                    stream: ref.watch(userRepositoryProvider).watchAllMembers(),
                    builder: (context, snapshot) {
                      final members = snapshot.data ?? [];
                      final now = DateTime.now();
                      final overdue = members.where((u) =>
                          u.paidUntil != null && u.paidUntil!.isBefore(now)).length;
                      final neverPaid = members.where((u) => u.paidUntil == null).length;
                      final total = overdue + neverPaid;
                      return _GestionCard(
                        label: 'Trésorerie',
                        count: '$total',
                        subtitle: 'cotisation${total > 1 ? 's' : ''} à régler',
                        onTap: () {},
                      );
                    },
                  ),
                ),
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
              _SectionHeader(title: 'Prochains matchs', onSeeAll: () => context.go(Routes.matches)),
              const SizedBox(height: 12),
              ...upcoming.take(2).map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () => context.push(Routes.matchDetail, extra: m),
                      child: _MatchCard(match: m),
                    ),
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

class _BirthdaySection extends ConsumerStatefulWidget {
  const _BirthdaySection();

  @override
  ConsumerState<_BirthdaySection> createState() => _BirthdaySectionState();
}

class _BirthdaySectionState extends ConsumerState<_BirthdaySection> {
  late DateTime _displayedMonth;
  int? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDay = now.day;
  }

  bool _isSameMonth(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1);
      _selectedDay = null;
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1);
      _selectedDay = null;
    });
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _displayedMonth = DateTime(now.year, now.month);
      _selectedDay = now.day;
    });
  }

  void _selectDay(int day) {
    setState(() => _selectedDay = (_selectedDay == day) ? null : day);
  }

  List<AppUser> _birthdaysForDay(List<AppUser> members, int month, int day) {
    return members.where((u) {
      if (!u.birthDateVisible || u.birthDate == null) return false;
      return u.birthDate!.month == month && u.birthDate!.day == day;
    }).toList();
  }

  Set<int> _birthdayDaysInMonth(List<AppUser> members, DateTime month) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final days = <int>{};
    for (final u in members) {
      if (!u.birthDateVisible || u.birthDate == null) continue;
      if (u.birthDate!.month == month.month && u.birthDate!.day <= daysInMonth) {
        days.add(u.birthDate!.day);
      }
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth = _isSameMonth(_displayedMonth, now);

    return StreamBuilder<List<AppUser>>(
      stream: ref.watch(userRepositoryProvider).watchAllMembers(),
      builder: (context, snapshot) {
        final members = snapshot.data ?? [];
        final birthdayDays = _birthdayDaysInMonth(members, _displayedMonth);

        final todayBirthdays = isCurrentMonth
            ? _birthdaysForDay(members, now.month, now.day)
            : <AppUser>[];

        final selectedBirthdays = _selectedDay != null
            ? _birthdaysForDay(members, _displayedMonth.month, _selectedDay!)
            : <AppUser>[];

        final monthBirthdayCount = birthdayDays.length;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader(title: 'Anniversaires'),
              const SizedBox(height: 12),

              // --- Today's birthdays banner (always visible if any) ---
              if (isCurrentMonth && todayBirthdays.isNotEmpty) ...[
                ...todayBirthdays.map((u) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _BirthdayCard(user: u, isToday: true),
                )),
                const SizedBox(height: 8),
              ],

              // --- Month navigation ---
              _MonthNavigator(
                month: _displayedMonth,
                birthdayCount: monthBirthdayCount,
                isCurrentMonth: isCurrentMonth,
                onPrevious: _previousMonth,
                onNext: _nextMonth,
                onToday: _goToToday,
              ),
              const SizedBox(height: 8),

              // --- Month calendar grid ---
              _MonthCalendar(
                month: _displayedMonth,
                now: now,
                birthdayDays: birthdayDays,
                selectedDay: _selectedDay,
                onDayTap: _selectDay,
              ),

              // --- Selected day birthdays ---
              if (_selectedDay != null) ...[
                const SizedBox(height: 12),
                if (selectedBirthdays.isEmpty)
                  _NoBirthdayCard(
                    day: _selectedDay!,
                    month: _displayedMonth.month,
                  )
                else
                  ...selectedBirthdays.map((u) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _BirthdayCard(
                      user: u,
                      isToday: isCurrentMonth && _selectedDay == now.day,
                    ),
                  )),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ─── Month navigator

class _MonthNavigator extends StatelessWidget {
  const _MonthNavigator({
    required this.month,
    required this.birthdayCount,
    required this.isCurrentMonth,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final DateTime month;
  final int birthdayCount;
  final bool isCurrentMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('MMMM yyyy', 'fr_FR').format(month);
    final capitalized = label[0].toUpperCase() + label.substring(1);

    return Row(
      children: [
        GestureDetector(
          onTap: onPrevious,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF4F4F4),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.chevron_left_rounded, size: 20, color: Color(0xFF333333)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Text(
                capitalized,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
              if (birthdayCount > 0)
                Text(
                  '$birthdayCount anniversaire${birthdayCount > 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF888888), fontFamily: MuscFonts.text),
                ),
            ],
          ),
        ),
        if (!isCurrentMonth)
          GestureDetector(
            onTap: onToday,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: MuscColors.yellow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Aujourd'hui",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black, fontFamily: MuscFonts.text),
              ),
            ),
          ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onNext,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF4F4F4),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF333333)),
          ),
        ),
      ],
    );
  }
}

// ─── Month calendar grid

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.now,
    required this.birthdayDays,
    required this.selectedDay,
    required this.onDayTap,
  });

  final DateTime month;
  final DateTime now;
  final Set<int> birthdayDays;
  final int? selectedDay;
  final ValueChanged<int> onDayTap;

  static const _dayHeaders = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday; // 1=Mon
    final leadingBlanks = firstWeekday - 1;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: _dayHeaders
              .map((d) => SizedBox(
                    width: 36,
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF999999), fontFamily: MuscFonts.text),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        ...List.generate(((leadingBlanks + daysInMonth + 6) ~/ 7), (week) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (col) {
                final index = week * 7 + col - leadingBlanks + 1;
                if (index < 1 || index > daysInMonth) {
                  return const SizedBox(width: 36, height: 36);
                }

                final isToday = month.year == now.year && month.month == now.month && index == now.day;
                final hasBirthday = birthdayDays.contains(index);
                final isSelected = index == selectedDay;

                return GestureDetector(
                  onTap: () => onDayTap(index),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? (isToday ? MuscColors.yellow : MuscColors.redDark)
                          : (isToday ? MuscColors.yellow.withValues(alpha: 0.3) : Colors.transparent),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$index',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: (isToday || isSelected || hasBirthday) ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected && !isToday
                                ? Colors.white
                                : (hasBirthday ? MuscColors.redDark : const Color(0xFF111111)),
                            fontFamily: MuscFonts.text,
                          ),
                        ),
                        if (hasBirthday)
                          Positioned(
                            bottom: 2,
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected && !isToday ? Colors.white : MuscColors.redDark,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }
}

// ─── Birthday card

class _BirthdayCard extends StatelessWidget {
  const _BirthdayCard({required this.user, this.isToday = false});
  final AppUser user;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isToday ? MuscColors.yellow : const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ClubAvatar(
            photoUrl: user.photoUrl,
            initials: '${user.firstName.isNotEmpty ? user.firstName[0] : ''}${user.lastName.isNotEmpty ? user.lastName[0] : ''}'.toUpperCase(),
            size: 40,
            backgroundColor: MuscColors.black,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday
                      ? 'Joyeux anniversaire ${user.firstName} !'
                      : '${user.firstName} ${user.lastName}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, fontFamily: MuscFonts.text),
                ),
                const SizedBox(height: 2),
                Text(
                  isToday
                      ? 'Souhaite-lui un bon anniversaire'
                      : '${user.birthDate!.day} ${DateFormat('MMMM', 'fr_FR').format(user.birthDate!)}',
                  style: TextStyle(fontSize: 13, color: Colors.black.withValues(alpha: 0.6), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
          Icon(Icons.cake_rounded, size: 24, color: isToday ? Colors.black : const Color(0xFF999999)),
        ],
      ),
    );
  }
}

class _NoBirthdayCard extends StatelessWidget {
  const _NoBirthdayCard({required this.day, required this.month});
  final int day;
  final int month;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = day == now.day && month == now.month;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withValues(alpha: 0.15), width: 1.5, strokeAlign: BorderSide.strokeAlignInside),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday
                      ? "Pas d'anniversaire aujourd'hui"
                      : "Pas d'anniversaire le $day/${month.toString().padLeft(2, '0')}",
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF111111), fontFamily: MuscFonts.text),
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
              _SectionHeader(title: 'Prochaines activités', onSeeAll: () => context.go(Routes.events)),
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

class _EventCard extends ConsumerStatefulWidget {
  const _EventCard({required this.event});
  final ClubEvent event;

  @override
  ConsumerState<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends ConsumerState<_EventCard> {
  bool _working = false;
  bool? _registeredOverride;

  String get _typeLabel => switch (widget.event.type) {
        EventType.screening => 'Projection',
        EventType.outing => 'Sortie',
        EventType.meeting => 'Réunion',
        EventType.generalAssembly => 'AG',
        EventType.social => 'Rencontre',
      };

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
      ref.invalidate(_dashboardEventRegistrationProvider(widget.event.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(registered ? 'Ta participation est annulée.' : 'C\'est noté, tu es inscrit !'),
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
    final dateStr = DateFormat('E. d MMM. à HH:mm', 'fr_FR').format(event.startsAt);
    final registrationAsync = ref.watch(_dashboardEventRegistrationProvider(event.id));
    final registered = _registeredOverride ?? registrationAsync.value ?? false;

    return Material(
      color: MuscColors.black,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.push(Routes.eventDetail, extra: event),
        child: Container(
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
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _working ? null : () => _toggleParticipation(registered),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: registered ? MuscColors.green : MuscColors.yellow,
                    foregroundColor: registered ? Colors.white : Colors.black,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: _working
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(
                          registered ? 'Je ne viens plus' : 'Je viens',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text),
                        ),
                ),
              ),
            ],
          ),
        ),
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
              _SectionHeader(title: 'Annonces du club', onSeeAll: () {}),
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
    return "A l'instant";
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

// ─────────────────────────────────────── Birthday celebration overlay

class _BirthdayCelebrationOverlay extends StatefulWidget {
  const _BirthdayCelebrationOverlay({required this.userName, required this.onDismiss});
  final String userName;
  final VoidCallback onDismiss;

  @override
  State<_BirthdayCelebrationOverlay> createState() => _BirthdayCelebrationOverlayState();
}

class _BirthdayCelebrationOverlayState extends State<_BirthdayCelebrationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final AnimationController _fadeController;
  late final List<_ConfettiParticle> _particles;
  final _random = math.Random();

  static const _colors = [
    Color(0xFFC4161C),
    Color(0xFFF5E400),
    Color(0xFF00703C),
    Color(0xFF2196F3),
    Colors.white,
    Color(0xFFFF69B4),
    Color(0xFFFF9800),
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..addListener(() => setState(() {}));
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400), value: 1.0);

    _particles = List.generate(60, (_) => _ConfettiParticle(
      x: _random.nextDouble(),
      y: -_random.nextDouble() * 0.3,
      speed: 0.15 + _random.nextDouble() * 0.35,
      size: 4 + _random.nextDouble() * 8,
      color: _colors[_random.nextInt(_colors.length)],
      rotation: _random.nextDouble() * math.pi * 2,
      rotationSpeed: (_random.nextDouble() - 0.5) * 4,
      drift: (_random.nextDouble() - 0.5) * 0.3,
    ));

    _confettiController.forward();
    Future.delayed(const Duration(seconds: 5), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _fadeController.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeController,
      child: GestureDetector(
        onTap: _dismiss,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: Colors.black.withValues(alpha: 0.6)),
            CustomPaint(
              painter: _ConfettiPainter(
                particles: _particles,
                progress: _confettiController.value,
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('\u{1F382}', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    const Text(
                      'Joyeux anniversaire !',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFamily: MuscFonts.display,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.userName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: MuscColors.yellow,
                        fontFamily: MuscFonts.display,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Toute la communauté MUSC TOGO\nte souhaite un merveilleux anniversaire ! \u{1F389}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.85),
                        fontFamily: MuscFonts.text,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.color,
    required this.rotation,
    required this.rotationSpeed,
    required this.drift,
  });

  final double x;
  final double y;
  final double speed;
  final double size;
  final Color color;
  final double rotation;
  final double rotationSpeed;
  final double drift;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.progress});

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentY = p.y + progress * 1.3 * p.speed / 0.5;
      final currentX = p.x + math.sin(progress * math.pi * 2 + p.rotation) * p.drift * 0.1;

      if (currentY > 1.1 || currentY < -0.1) continue;

      final px = currentX * size.width;
      final py = currentY * size.height;
      final angle = p.rotation + progress * p.rotationSpeed * math.pi;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);

      final paint = Paint()..color = p.color;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

