import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';
import 'event_ui.dart';

/// Liste des événements (maquettes Activites, ActivitesBureau, décision du
/// 11 déc.) : onglets À venir / Passés, « À la une » = le prochain événement
/// non annulé, passés groupés par mois (Terminé, Tu y étais, Annulé).
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  int _refreshKey = 0;
  bool _showPast = false;
  String _searchQuery = '';
  DateTime? _filterDate;

  Future<void> _refresh() async {
    setState(() => _refreshKey++);
    ref.invalidate(attendanceOverviewProvider);
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<void> _pickFilterDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 365 * 3)),
      locale: const Locale('fr'),
    );
    if (!mounted || picked == null) return;
    setState(() => _filterDate = picked);
  }

  List<ClubEvent> _filter(List<ClubEvent> source) {
    final q = _searchQuery.trim().toLowerCase();
    final day = _filterDate;
    return source.where((e) {
      if (q.isNotEmpty &&
          !e.title.toLowerCase().contains(q) &&
          !e.location.toLowerCase().contains(q) &&
          !eventTypeLabel(e.type).toLowerCase().contains(q)) {
        return false;
      }
      if (day != null) {
        final d = e.startsAt.toLocal();
        if (d.year != day.year || d.month != day.month || d.day != day.day) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final canManage = profile.canManageClub;
    final user = ref.watch(currentUserProvider).value;
    final overview =
        ref.watch(attendanceOverviewProvider).value ??
        const AttendanceOverview.empty();
    final repository = ref.watch(eventRepositoryProvider);
    final filtering = _searchQuery.trim().isNotEmpty || _filterDate != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: StreamBuilder<List<ClubEvent>>(
        key: ValueKey('$_refreshKey-$_showPast'),
        stream: _showPast
            ? repository.watchPast(profile)
            : repository.watchUpcoming(profile),
        builder: (context, snapshot) {
          final loading =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;
          final all = (snapshot.data ?? const <ClubEvent>[]).toList()
            ..sort(
              (a, b) => _showPast
                  ? b.startsAt.compareTo(a.startsAt)
                  : a.startsAt.compareTo(b.startsAt),
            );
          final events = _filter(all);

          Widget body;
          if (snapshot.hasError && !snapshot.hasData) {
            body = SliverToBoxAdapter(child: _ErrorState(onRetry: _refresh));
          } else if (loading) {
            body = const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          } else if (events.isEmpty) {
            body = SliverToBoxAdapter(
              child: _EmptyState(past: _showPast, filtering: filtering),
            );
          } else if (_showPast) {
            body = _PastList(
              events: events,
              overview: overview,
              canManage: canManage,
            );
          } else {
            body = _UpcomingList(
              events: events,
              overview: overview,
              canManage: canManage,
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: MuscColors.red,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    initials: _initials(
                      user?.firstName ?? '',
                      user?.lastName ?? '',
                    ),
                    photoUrl: user?.photoUrl,
                    firstName: user?.firstName ?? '',
                    subtitle: canManage ? 'Bureau' : _greeting(),
                    canManage: canManage,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Les événements\n',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: canManage ? 'à gérer' : 'du club à Lomé',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF555555),
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(
                            fontSize: 28,
                            color: Color(0xFF111111),
                            fontFamily: MuscFonts.text,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _PeriodTabs(
                          showPast: _showPast,
                          onChanged: (past) {
                            if (past != _showPast) {
                              setState(() => _showPast = past);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        _SearchBar(
                          onChanged: (q) => setState(() => _searchQuery = q),
                          filterDate: _filterDate,
                          onDateFilter: _pickFilterDate,
                          onClearDate: () => setState(() => _filterDate = null),
                        ),
                      ],
                    ),
                  ),
                ),
                if (canManage && !_showPast && !loading)
                  SliverToBoxAdapter(
                    child: _BureauStats(events: all, overview: overview),
                  ),
                body,
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).padding.bottom + 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  static String _initials(String firstName, String lastName) {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$f$l'.isEmpty ? '?' : '$f$l';
  }
}

void _openEvent(BuildContext context, ClubEvent event, bool canManage) =>
    context.push(canManage ? Routes.eventManage : Routes.eventDetail, extra: event);

bool _isNew(ClubEvent event) {
  final created = event.createdAt;
  return created != null && DateTime.now().difference(created).inDays < 3;
}

// ── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.initials,
    required this.photoUrl,
    required this.firstName,
    required this.subtitle,
    required this.canManage,
  });

  final String initials;
  final String? photoUrl;
  final String firstName;
  final String subtitle;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 12,
        24,
        0,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Mon profil',
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: MuscColors.yellow, spreadRadius: 2),
                  ],
                ),
                child: ClubAvatar(
                  photoUrl: photoUrl,
                  initials: initials,
                  size: 52,
                  backgroundColor: Colors.black,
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
                  firstName.isEmpty ? 'Moi' : firstName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF555555),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ],
            ),
          ),
          if (canManage)
            Semantics(
              button: true,
              label: 'Créer un événement',
              child: GestureDetector(
                onTap: () => context.push(Routes.eventForm),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: MuscColors.yellow,
                  ),
                  child: const Icon(Icons.add, color: Colors.black, size: 24),
                ),
              ),
            )
          else
            Semantics(
              button: true,
              label: 'Notifications',
              child: GestureDetector(
                onTap: () => context.push(Routes.notifications),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF1F1F1),
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Color(0xFF111111),
                    size: 22,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Onglets À venir / Passés ────────────────────────────────────────────────

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.showPast, required this.onChanged});
  final bool showPast;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool selected, bool past) => Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: GestureDetector(
          onTap: () => onChanged(past),
          child: Container(
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected
                    ? const Color(0xFF111111)
                    : const Color(0xFF6B7280),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
        ),
      ),
    );

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F3),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [tab('À venir', !showPast, false), tab('Passés', showPast, true)],
      ),
    );
  }
}

// ── Search bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  const _SearchBar({
    required this.onChanged,
    required this.onDateFilter,
    required this.onClearDate,
    this.filterDate,
  });
  final ValueChanged<String> onChanged;
  final VoidCallback onDateFilter;
  final VoidCallback onClearDate;
  final DateTime? filterDate;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = widget.filterDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.only(left: 18, right: 6),
          child: Row(
            children: [
              const Icon(Icons.search, color: Color(0xFF555555), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: (q) {
                    setState(() {});
                    widget.onChanged(q);
                  },
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Chercher un événement',
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B6B6B),
                      fontFamily: MuscFonts.text,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty)
                IconButton(
                  tooltip: 'Effacer la recherche',
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                    widget.onChanged('');
                  },
                  icon: const Icon(Icons.close, color: Color(0xFF555555), size: 20),
                ),
              Semantics(
                button: true,
                label: 'Choisir une date',
                child: GestureDetector(
                  onTap: widget.onDateFilter,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: date != null ? MuscColors.red : MuscColors.yellow,
                    ),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      color: date != null ? Colors.white : Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (date != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Semantics(
              button: true,
              label: 'Retirer le filtre de date',
              child: GestureDetector(
                onTap: widget.onClearDate,
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: MuscColors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        eventDay(date),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontFamily: MuscFonts.text,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.close, color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Bureau stats ─────────────────────────────────────────────────────────────

class _BureauStats extends StatelessWidget {
  const _BureauStats({required this.events, required this.overview});
  final List<ClubEvent> events;
  final AttendanceOverview overview;

  @override
  Widget build(BuildContext context) {
    final active = events.where((e) => !e.isCancelled).toList();
    final registered = active.fold<int>(
      0,
      (sum, e) => sum + overview.countFor(e.id),
    );
    final weekEnd = DateTime.now().add(const Duration(days: 7));
    final thisWeek = active.where((e) => e.startsAt.isBefore(weekEnd)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          _StatTile(value: '${active.length}', label: 'à venir'),
          const SizedBox(width: 10),
          _StatTile(value: '$thisWeek', label: 'cette semaine'),
          const SizedBox(width: 10),
          _StatTile(value: '$registered', label: 'inscrits'),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF333333),
                fontFamily: MuscFonts.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── États ────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.past, required this.filtering});
  final bool past;
  final bool filtering;

  @override
  Widget build(BuildContext context) {
    final (title, text) = filtering
        ? ('Aucun résultat', 'Essaie un autre mot ou une autre date.')
        : past
        ? (
            'Aucun événement passé',
            'Les événements terminés du club apparaîtront ici.',
          )
        : (
            'Aucun événement prévu',
            "Le bureau publie ici les événements : projections et sorties. Tu seras prévenu dès qu'une activité est annoncée.",
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF1F1F1),
            ),
            child: Icon(
              filtering ? Icons.search_off_rounded : Icons.calendar_today_rounded,
              color: const Color(0xFF111111),
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111111),
              fontFamily: MuscFonts.text,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 280,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Color(0xFF555555),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
    child: Column(
      children: [
        const Text(
          'Les événements ne sont pas disponibles.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF555555),
            fontFamily: MuscFonts.text,
          ),
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}

// ── À venir ──────────────────────────────────────────────────────────────────

class _UpcomingList extends StatelessWidget {
  const _UpcomingList({
    required this.events,
    required this.overview,
    required this.canManage,
  });
  final List<ClubEvent> events;
  final AttendanceOverview overview;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final featured = events.where((e) => !e.isCancelled).firstOrNull;
    final rest = events.where((e) => e != featured).toList();

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      sliver: SliverList.list(
        children: [
          if (featured != null) ...[
            _FeaturedCard(
              event: featured,
              count: overview.countFor(featured.id),
              going: overview.isGoing(featured.id),
              canManage: canManage,
            ),
            const SizedBox(height: 18),
          ],
          for (int i = 0; i < rest.length; i += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _SmallCard(
                      event: rest[i],
                      overview: overview,
                      canManage: canManage,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < rest.length
                        ? _SmallCard(
                            event: rest[i + 1],
                            overview: overview,
                            canManage: canManage,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.event,
    required this.count,
    required this.going,
    required this.canManage,
  });
  final ClubEvent event;
  final int count;
  final bool going;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (event.location.isNotEmpty) event.location,
      eventTypeLabel(event.type),
      if (count > 0) attendeesLabel(count),
    ].join(' · ');

    return Semantics(
      button: true,
      label: 'À la une : ${event.title}',
      child: GestureDetector(
        onTap: () => _openEvent(context, event, canManage),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 28,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClubNetworkImage(
                    url: event.imageUrl,
                    width: double.infinity,
                    height: 180,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: canManage
                        ? const GlassChip(label: 'Publiée')
                        : going
                        ? const EventBadge.going()
                        : GlassChip(label: eventTypeLabel(event.type)),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GlassChip(label: eventShortDay(event.startsAt)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      details,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF555555),
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.event,
    required this.overview,
    required this.canManage,
  });
  final ClubEvent event;
  final AttendanceOverview overview;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final cancelled = event.isCancelled;
    final Widget? badge = cancelled
        ? const EventBadge.cancelled()
        : canManage
        ? const EventBadge.published()
        : overview.isGoing(event.id)
        ? const EventBadge.going()
        : _isNew(event)
        ? const EventBadge.fresh()
        : null;
    final subtitle = canManage
        ? '${eventDay(event.startsAt)} | ${overview.countFor(event.id)} inscrits'
        : eventDateTime(event.startsAt);

    return Semantics(
      button: true,
      label: event.title,
      child: GestureDetector(
        onTap: () => _openEvent(context, event, canManage),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClubNetworkImage(
                    url: event.imageUrl,
                    width: double.infinity,
                    height: 120,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  if (badge != null) Positioned(top: 10, left: 10, child: badge),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: cancelled
                        ? const Color(0xFF888888)
                        : const Color(0xFF111111),
                    decoration: cancelled ? TextDecoration.lineThrough : null,
                    height: 1.25,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF555555),
                    fontFamily: MuscFonts.text,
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

// ── Passés ───────────────────────────────────────────────────────────────────

class _PastList extends StatelessWidget {
  const _PastList({
    required this.events,
    required this.overview,
    required this.canManage,
  });
  final List<ClubEvent> events;
  final AttendanceOverview overview;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    String? month;
    for (final event in events) {
      final label = eventMonth(event.startsAt);
      if (label != month) {
        month = label;
        children.add(
          Padding(
            padding: EdgeInsets.only(top: children.isEmpty ? 0 : 12, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PastRow(
            event: event,
            overview: overview,
            canManage: canManage,
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      sliver: SliverList.list(children: children),
    );
  }
}

class _PastRow extends StatelessWidget {
  const _PastRow({
    required this.event,
    required this.overview,
    required this.canManage,
  });
  final ClubEvent event;
  final AttendanceOverview overview;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final cancelled = event.isCancelled;
    final badge = cancelled
        ? const EventBadge.cancelled()
        : !canManage && overview.wasPresent(event.id)
        ? const EventBadge.attended()
        : const EventBadge.finished();
    final count = overview.countFor(event.id);
    final subtitle = canManage && !cancelled
        ? '${eventDay(event.startsAt)} | $count inscrits'
        : eventDay(event.startsAt);

    return Semantics(
      button: true,
      label: event.title,
      child: GestureDetector(
        onTap: () => _openEvent(context, event, canManage),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClubNetworkImage(
                url: event.imageUrl,
                width: 72,
                height: 72,
                borderRadius: BorderRadius.circular(18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: cancelled
                            ? const Color(0xFF888888)
                            : const Color(0xFF111111),
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF555555),
                        fontFamily: MuscFonts.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              badge,
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
