import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../../../core/widgets/club_top_bar.dart';
import '../../events/domain/club_event.dart';
import '../../events/presentation/event_ui.dart';
import '../../matches/domain/football_match.dart';
import '../../payments/domain/dues_status.dart';
import '../../payments/domain/payment.dart';
import '../../posts/domain/post.dart';
import '../domain/app_user.dart';
import '../domain/profile.dart';
import 'birthday_widgets.dart';
import 'community_screen.dart';

// Tableau de bord v2 (maquettes Accueil2, Accueil2SansAnniv, Accueil2Retard,
// Accueil2Bureau du 11 déc.). Même écran pour tous les rôles ; le bloc
// « Gestion » s'ajoute pour le bureau (Adhésions) et la trésorerie.

final _dashMatchesProvider = StreamProvider.autoDispose<List<FootballMatch>>(
  (ref) => ref.watch(matchRepositoryProvider).watchMatches(),
);

final _dashEventsProvider = StreamProvider.autoDispose<List<ClubEvent>>(
  (ref) => ref.watch(eventRepositoryProvider).watchUpcoming(ref.watch(profileProvider)),
);

final _dashPostsProvider = StreamProvider.autoDispose<List<Post>>(
  (ref) => ref.watch(postRepositoryProvider).watchPosts(ref.watch(profileProvider)),
);

final _dashMembersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAllMembers(),
);

final _dashPendingProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(membershipRepositoryProvider).watchPendingRequests(),
);

final _dashMonthPaymentsProvider = StreamProvider.autoDispose<List<Payment>>((ref) {
  final now = DateTime.now();
  return ref.watch(paymentRepositoryProvider).watchClubPaymentsSince(DateTime(now.year, now.month));
});

const _grey = Color(0xFFF4F4F4);
const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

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

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(_dashMatchesProvider)
      ..invalidate(_dashEventsProvider)
      ..invalidate(_dashPostsProvider)
      ..invalidate(_dashMembersProvider)
      ..invalidate(_dashPendingProvider)
      ..invalidate(_dashMonthPaymentsProvider)
      ..invalidate(attendanceOverviewProvider);
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final late = duesStatus(paidUntil: user.paidUntil, now: DateTime.now()) == DuesStatus.late;

    final sections = <Widget>[
      if (late) _OverdueBanner(paidUntil: user.paidUntil!),
      if (profile.hasManagementSpace) _GestionSection(profile: profile),
      const _MatchSection(),
      const _BirthdaySection(),
      const _EventSection(),
      const _NewsSection(),
    ];

    return RefreshIndicator(
      color: MuscColors.red,
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        children: [
          const ClubTopBar(),
          _Greeting(user: user),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  if (i > 0) const SizedBox(height: 24),
                  sections[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────── Salutation

class _Greeting extends StatelessWidget {
  const _Greeting({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final birthday = user.birthDate != null &&
        user.birthDate!.month == now.month &&
        user.birthDate!.day == now.day;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 20, height: 1.2, color: _ink, fontFamily: MuscFonts.text),
            children: [
              TextSpan(text: birthday ? "Bon anniv' " : 'Salut ', style: const TextStyle(fontWeight: FontWeight.w400)),
              TextSpan(text: user.firstName, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (birthday) const TextSpan(text: ' !', style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Éléments communs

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
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
              ),
            ),
          ),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              borderRadius: BorderRadius.circular(12),
              child: const SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    'Tout voir',
                    style: TextStyle(
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                      color: _ink,
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _grey, borderRadius: BorderRadius.circular(24)),
        child: Text(message, style: const TextStyle(fontSize: 16, height: 1.4, color: _muted, fontFamily: MuscFonts.text)),
      );
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(color: _grey, borderRadius: BorderRadius.circular(24)),
      );
}

// ─────────────────────────────────────── Cotisation en retard

class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner({required this.paidUntil});
  final DateTime paidUntil;

  @override
  Widget build(BuildContext context) {
    final since = DateFormat('dd/MM').format(paidUntil.toLocal());
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(color: MuscColors.yellow, borderRadius: BorderRadius.circular(24)),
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
                        "Ta cotisation est en retard depuis le $since. Règle-la auprès d'un trésorier.",
                        style: const TextStyle(fontSize: 16, height: 1.4, color: Colors.black, fontFamily: MuscFonts.text),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PillButton(
              label: 'Voir ma cotisation',
              background: Colors.black,
              foreground: Colors.white,
              onTap: () => context.push(Routes.memberCard),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.icon,
    this.busy = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: busy ? null : onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: busy
              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: foreground),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: foreground, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Gestion (bureau / trésorerie)

class _GestionSection extends ConsumerWidget {
  const _GestionSection({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = <Widget>[
      if (profile.canManageClub)
        Builder(builder: (context) {
          final pending = ref.watch(_dashPendingProvider).value;
          final count = pending?.length;
          return _GestionCard(
            label: 'Adhésions',
            count: count == null ? '–' : '$count',
            subtitle: count == 0
                ? 'aucune en attente'
                : (count == 1 ? 'adhésion à examiner' : 'adhésions à examiner'),
            onTap: () => context.go('${Routes.community}?onglet=${CommunityScreen.adhesionsTab}'),
          );
        }),
      if (profile.canManageTreasury)
        Builder(builder: (context) {
          final payments = ref.watch(_dashMonthPaymentsProvider).value;
          final count = payments?.length;
          return _GestionCard(
            label: 'Trésorerie',
            count: count == null ? '–' : '$count',
            subtitle: count == 1 ? 'cotisation ce mois' : 'cotisations ce mois',
            onTap: () => showEventSnack(context, 'Le suivi des cotisations arrive bientôt.'),
          );
        }),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: const Text(
            'Gestion',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: tiles[i]),
              ],
              // Une seule tuile : elle garde la moitié de la largeur.
              if (tiles.length == 1) ...[const SizedBox(width: 12), const Expanded(child: SizedBox())],
            ],
          ),
        ),
      ],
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
    return Semantics(
      button: true,
      label: '$label : $count $subtitle',
      excludeSemantics: true,
      child: Material(
        color: MuscColors.yellow,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 132),
            padding: const EdgeInsets.all(16),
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
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(count, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.1, color: Colors.black, fontFamily: MuscFonts.text)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black, fontFamily: MuscFonts.text)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────── Prochain match

class _MatchSection extends ConsumerWidget {
  const _MatchSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(_dashMatchesProvider);
    final events = ref.watch(_dashEventsProvider).value ?? const <ClubEvent>[];
    final now = DateTime.now();

    final candidates = (matchesAsync.value ?? const <FootballMatch>[])
        .where((m) =>
            m.status == MatchStatus.live ||
            (m.status == MatchStatus.scheduled && m.kickoffAt.isAfter(now.subtract(const Duration(hours: 2)))))
        .toList()
      ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt));
    final next = candidates.firstOrNull;
    final screening = next == null
        ? null
        : events.where((e) => e.matchId == next.id && !e.isCancelled).firstOrNull;

    final Widget body;
    if (next != null) {
      body = _MatchCard(match: next, hasScreening: screening != null);
    } else if (matchesAsync.isLoading) {
      body = const _LoadingCard(height: 96);
    } else if (matchesAsync.hasError) {
      body = const _EmptyCard('Les matchs ne sont pas disponibles pour le moment.');
    } else {
      body = const _EmptyCard('Aucun match programmé pour le moment.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: 'Prochain match', onSeeAll: () => context.go(Routes.matches)),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, required this.hasScreening});
  final FootballMatch match;
  final bool hasScreening;

  @override
  Widget build(BuildContext context) {
    final day = eventDay(match.kickoffAt);
    final time = DateFormat('HH:mm').format(match.kickoffAt.toLocal());
    final live = match.status == MatchStatus.live;
    final left = match.home ? 'Man United' : match.opponent;
    final right = match.home ? match.opponent : 'Man United';
    const teamStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.2, color: Colors.white, fontFamily: MuscFonts.text);

    return Semantics(
      button: true,
      label: '$left contre $right, $day à $time${hasScreening ? ', projection au club' : ''}',
      excludeSemantics: true,
      child: Material(
        color: MuscColors.black,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => context.push(Routes.matchDetail, extra: match),
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: Text(left, textAlign: TextAlign.right, style: teamStyle)),
                const SizedBox(width: 6),
                const _ShieldIcon(),
                const SizedBox(width: 6),
                SizedBox(
                  width: 84,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(day, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85), fontFamily: MuscFonts.text)),
                      Text(time, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
                      if (live || hasScreening) ...[
                        const SizedBox(height: 4),
                        Container(
                          height: 24,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: live ? MuscColors.red : MuscColors.yellow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            live ? 'En direct' : 'Projection',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: live ? Colors.white : Colors.black,
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const _ShieldIcon(),
                const SizedBox(width: 6),
                Expanded(child: Text(right, style: teamStyle)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  const _ShieldIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.1)),
      alignment: Alignment.center,
      child: Icon(Icons.shield_outlined, size: 20, color: Colors.white.withValues(alpha: 0.75)),
    );
  }
}

// ─────────────────────────────────────── Anniversaires (bandeau semaine)

class _BirthdaySection extends ConsumerStatefulWidget {
  const _BirthdaySection();

  @override
  ConsumerState<_BirthdaySection> createState() => _BirthdaySectionState();
}

class _BirthdaySectionState extends ConsumerState<_BirthdaySection> {
  DateTime _selected = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(_dashMembersProvider).value ?? const <AppUser>[];
    final byDay = birthdaysByDay(members);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: 'Anniversaires', onSeeAll: () => context.push(Routes.birthdays)),
        const SizedBox(height: 4),
        BirthdayWeekPicker(
          selected: _selected,
          byDay: byDay,
          onSelected: (day) => setState(() => _selected = day),
        ),
        const SizedBox(height: 24),
        BirthdayDayCard(
          day: _selected,
          byDay: byDay,
          onTap: () => context.push(Routes.birthdays),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────── Prochain événement

class _EventSection extends ConsumerWidget {
  const _EventSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_dashEventsProvider);
    final events = [...(async.value ?? const <ClubEvent>[])]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final next = events.where((e) => !e.isCancelled).firstOrNull;

    final Widget body;
    if (next != null) {
      body = _NextEventCard(event: next);
    } else if (async.isLoading) {
      body = const _LoadingCard(height: 300);
    } else if (async.hasError) {
      body = const _EmptyCard('Les événements ne sont pas disponibles pour le moment.');
    } else {
      body = const _EmptyCard('Aucun événement prévu pour le moment.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: 'Prochain événement', onSeeAll: () => context.go(Routes.events)),
        const SizedBox(height: 16),
        body,
      ],
    );
  }
}

class _NextEventCard extends ConsumerStatefulWidget {
  const _NextEventCard({required this.event});
  final ClubEvent event;

  @override
  ConsumerState<_NextEventCard> createState() => _NextEventCardState();
}

class _NextEventCardState extends ConsumerState<_NextEventCard> {
  bool _working = false;
  bool? _override;

  Future<void> _toggle(bool going) async {
    setState(() => _working = true);
    try {
      final repository = ref.read(eventRepositoryProvider);
      if (going) {
        await repository.unregister(widget.event.id);
      } else {
        await repository.register(widget.event.id);
      }
      if (!mounted) return;
      setState(() => _override = !going);
      showEventSnack(context, going ? 'Ta participation est annulée.' : "C'est noté, tu viens !");
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  static String _when(DateTime dt) {
    final local = dt.toLocal();
    final day = _cap(DateFormat('EEE', 'fr_FR').format(local));
    final hour = local.minute == 0 ? '${local.hour} h' : '${local.hour} h ${local.minute.toString().padLeft(2, '0')}';
    return '$day $hour';
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final overview = ref.watch(attendanceOverviewProvider).value;
    final serverGoing = overview?.isGoing(event.id) ?? false;
    final going = _override ?? serverGoing;
    if (_override != null && _override == serverGoing) _override = null;
    final count = overview?.countFor(event.id) ?? 0;
    final local = event.startsAt.toLocal();
    final meta = [
      _when(event.startsAt),
      if (event.location.isNotEmpty) event.location,
      attendeesLabel(count),
    ].join(' | ');

    return Material(
      color: _grey,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.eventDetail, extra: event),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClubNetworkImage(
                  url: event.imageUrl,
                  width: double.infinity,
                  height: 160,
                  placeholder: _EventImagePlaceholder(type: event.type),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: MuscColors.red, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('MMM', 'fr_FR').format(local),
                          style: const TextStyle(fontSize: 13, color: Colors.white, fontFamily: MuscFonts.text),
                        ),
                        Text(
                          '${local.day}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.1, color: Colors.white, fontFamily: MuscFonts.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.2, color: _ink, fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 8),
                  Text(meta, style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text)),
                  const SizedBox(height: 12),
                  if (!event.isFree)
                    _PillButton(
                      label: 'Voir le détail',
                      background: Colors.black,
                      foreground: Colors.white,
                      onTap: () => context.push(Routes.eventDetail, extra: event),
                    )
                  else if (going)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const _PillButton(
                          label: 'Tu viens',
                          icon: Icons.check_rounded,
                          background: MuscColors.green,
                          foreground: Colors.white,
                          onTap: null,
                        ),
                        InkWell(
                          onTap: _working ? null : () => _toggle(true),
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: _working
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(
                                        'Je ne viens plus',
                                        style: TextStyle(
                                          fontSize: 16,
                                          decoration: TextDecoration.underline,
                                          color: _ink,
                                          fontFamily: MuscFonts.text,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    _PillButton(
                      label: 'Je viens',
                      background: MuscColors.yellow,
                      foreground: Colors.black,
                      busy: _working,
                      onTap: () => _toggle(false),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventImagePlaceholder extends StatelessWidget {
  const _EventImagePlaceholder({required this.type});
  final EventType type;

  @override
  Widget build(BuildContext context) {
    final icon = switch (type) {
      EventType.screening => Icons.live_tv_rounded,
      EventType.outing => Icons.directions_bus_rounded,
      EventType.meeting => Icons.groups_rounded,
      EventType.generalAssembly => Icons.how_to_vote_rounded,
      EventType.social => Icons.volunteer_activism_rounded,
    };
    return Container(
      height: 160,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MuscColors.black, MuscColors.redDark],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 48, color: Colors.white.withValues(alpha: 0.5)),
    );
  }
}

// ─────────────────────────────────────── Dernières annonces

class _NewsSection extends ConsumerWidget {
  const _NewsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_dashPostsProvider);
    final posts = (async.value ?? const <Post>[]).take(2).toList();

    final List<Widget> body;
    if (posts.isNotEmpty) {
      body = [
        for (var i = 0; i < posts.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          _NewsRow(post: posts[i]),
        ],
      ];
    } else if (async.isLoading) {
      body = const [_LoadingCard(height: 128)];
    } else if (async.hasError) {
      body = const [_EmptyCard('Les annonces ne sont pas disponibles pour le moment.')];
    } else {
      body = const [_EmptyCard('Aucune annonce pour le moment.')];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: 'Dernières annonces', onSeeAll: () => context.go(Routes.news)),
        const SizedBox(height: 16),
        ...body,
      ],
    );
  }
}

String _postTypeLabel(Post post) => post.type == AnnouncementType.evenement ? 'Événement' : 'Message';

class _NewsRow extends StatelessWidget {
  const _NewsRow({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM', 'fr_FR').format(post.publishedAt.toLocal());
    return InkWell(
      onTap: () => context.push(Routes.announcement(post.id), extra: post),
      borderRadius: BorderRadius.circular(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClubNetworkImage(
            url: post.imageUrl,
            width: 128,
            height: 128,
            borderRadius: BorderRadius.circular(24),
            placeholder: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(color: const Color(0xFFEDEDED), borderRadius: BorderRadius.circular(24)),
              alignment: Alignment.center,
              child: Icon(
                post.type == AnnouncementType.evenement ? Icons.event_rounded : Icons.campaign_outlined,
                size: 40,
                color: const Color(0xFF999999),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 128,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_postTypeLabel(post)} | $date${post.pinned ? ' · Épinglée' : ''}',
                    style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                  ),
                  const Spacer(),
                  const SizedBox(
                    height: 32,
                    child: Row(
                      children: [
                        Text(
                          'Voir plus',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: MuscColors.redDark, fontFamily: MuscFonts.text),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded, size: 16, color: MuscColors.redDark),
                      ],
                    ),
                  ),
                ],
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

