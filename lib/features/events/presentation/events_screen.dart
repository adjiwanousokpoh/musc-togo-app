import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  int _refreshKey = 0;
  String _searchQuery = '';
  DateTime? _filterDate;

  Future<void> _refresh() async {
    setState(() => _refreshKey++);
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> _pickFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      locale: const Locale('fr'),
    );
    if (!mounted) return;
    setState(() => _filterDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final canManage = profile.canManageClub;
    final user = ref.watch(currentUserProvider).value;
    final firstName = user?.firstName ?? '';
    final initials = _initials(user?.firstName ?? '', user?.lastName ?? '');
    final photoUrl = user?.photoUrl;

    final repository = ref.watch(eventRepositoryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: StreamBuilder<List<ClubEvent>>(
        key: ValueKey(_refreshKey),
        stream: canManage ? repository.watchAll() : repository.watchUpcoming(profile),
        builder: (context, snapshot) {
          final loading = !snapshot.hasData;
          final error = snapshot.hasError;

          // Tri par date puis filtres
          var events = (snapshot.data ?? []).toList()
            ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            events = events.where((e) => e.title.toLowerCase().contains(q)).toList();
          }
          if (_filterDate != null) {
            events = events.where((e) =>
              e.startsAt.year == _filterDate!.year &&
              e.startsAt.month == _filterDate!.month &&
              e.startsAt.day == _filterDate!.day
            ).toList();
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: MuscColors.red,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(
                  initials: initials,
                  photoUrl: photoUrl,
                  firstName: firstName,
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
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Les événements\n',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111111),
                                fontFamily: MuscFonts.text,
                                height: 1.15,
                              ),
                            ),
                            TextSpan(
                              text: canManage ? 'à gérer' : 'du club à Lomé',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF555555),
                                fontFamily: MuscFonts.text,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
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
              if (canManage && !loading && events.isNotEmpty)
                SliverToBoxAdapter(child: _BureauStats(events: events)),
              if (error)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            'Les événements ne sont pas disponibles.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Color(0xFF555555)),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => ref.invalidate(eventRepositoryProvider),
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (loading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (events.isEmpty)
                SliverToBoxAdapter(child: _EmptyState())
              else if (!canManage)
                _MemberEventsList(events: events)
              else
                _BureauEventsList(events: events),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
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

// ── Header ──────────────────────────────────────────────────────────────────

class _Header extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.push(Routes.profile),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: MuscColors.yellow, blurRadius: 0, spreadRadius: 2)],
              ),
              child: ClubAvatar(
                photoUrl: photoUrl,
                initials: initials,
                size: 52,
                backgroundColor: Colors.black,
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
                  style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
          if (canManage)
            GestureDetector(
              onTap: () => context.push(Routes.eventForm),
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: MuscColors.yellow),
                child: const Icon(Icons.add, color: Colors.black, size: 24),
              ),
            )
          else
            GestureDetector(
              onTap: () => context.push(Routes.notifications),
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF1F1F1)),
                child: const Icon(Icons.notifications_outlined, color: Color(0xFF111111), size: 22),
              ),
            ),
        ],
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
    final hasDate = widget.filterDate != null;
    final dateLabel = hasDate ? DateFormat('d MMM.', 'fr_FR').format(widget.filterDate!) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 4))],
          ),
          padding: const EdgeInsets.only(left: 18, right: 6),
          child: Row(
            children: [
              const Icon(Icons.search, color: Color(0xFF555555), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: widget.onChanged,
                  style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  decoration: const InputDecoration(
                    hintText: 'Chercher un événement',
                    hintStyle: TextStyle(fontSize: 16, color: Color(0xFF6B6B6B), fontFamily: MuscFonts.text),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.close, color: Color(0xFF555555), size: 20),
                  ),
                ),
              GestureDetector(
                onTap: widget.onDateFilter,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasDate ? MuscColors.red : MuscColors.yellow,
                  ),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    color: hasDate ? Colors.white : Colors.black,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasDate)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: GestureDetector(
              onTap: widget.onClearDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: MuscColors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dateLabel!,
                      style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.close, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Bureau stats bar ─────────────────────────────────────────────────────────

class _BureauStats extends StatelessWidget {
  const _BureauStats({required this.events});
  final List<ClubEvent> events;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = events.where((e) => e.startsAt.isAfter(now)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          _StatTile(value: '$upcoming', label: 'à venir'),
          const SizedBox(width: 10),
          _StatTile(value: '0', label: 'brouillon'),
          const SizedBox(width: 10),
          _StatTile(value: '—', label: 'inscrits'),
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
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
              style: const TextStyle(fontSize: 13, color: Color(0xFF333333), fontFamily: MuscFonts.text),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF1F1F1)),
            child: const Icon(Icons.calendar_today_rounded, color: Color(0xFF111111), size: 30),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucun événement prévu',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111111),
              fontFamily: MuscFonts.text,
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(
            width: 280,
            child: Text(
              'Le bureau publie ici les événements : projections et sorties. Tu seras prévenu dès qu\'une activité est annoncée.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFF555555), fontFamily: MuscFonts.text),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Member events list ────────────────────────────────────────────────────────

class _MemberEventsList extends StatelessWidget {
  const _MemberEventsList({required this.events});
  final List<ClubEvent> events;

  @override
  Widget build(BuildContext context) {
    final featured = events.first;
    final rest = events.skip(1).toList();

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'À la une',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
            const SizedBox(height: 4),
            _FeaturedCard(event: featured),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Prochains événements',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < rest.length && i < 2; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _SmallCard(event: rest[i])),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Bureau events list ────────────────────────────────────────────────────────

class _BureauEventsList extends StatelessWidget {
  const _BureauEventsList({required this.events});
  final List<ClubEvent> events;

  @override
  Widget build(BuildContext context) {
    final featured = events.first;
    final rest = events.skip(1).toList();

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'À la une',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 8),
            _FeaturedCard(event: featured, forBureau: true),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Tous les événements',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111111),
                  fontFamily: MuscFonts.text,
                ),
              ),
              const SizedBox(height: 8),
              ...rest.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _BureauEventRow(event: e),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Featured card ─────────────────────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.event, this.forBureau = false});
  final ClubEvent event;
  final bool forBureau;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('d MMM.', 'fr_FR').format(event.startsAt);
    final typeLabel = _typeLabel(event.type);

    return GestureDetector(
      onTap: () => context.push(
        forBureau ? Routes.eventManage : Routes.eventDetail,
        extra: event,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 28, offset: Offset(0, 8))],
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
                  child: _Chip(
                    label: forBureau ? 'Publiée' : typeLabel,
                    glassmorphism: true,
                  ),
                ),
                Positioned(top: 12, right: 12, child: _Chip(label: dateLabel, glassmorphism: true)),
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
                    'Lomé · $typeLabel',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _typeLabel(EventType type) => switch (type) {
    EventType.screening => 'Projection',
    EventType.outing => 'Sortie',
    EventType.meeting => 'Réunion',
    EventType.generalAssembly => 'Assemblée générale',
    EventType.social => 'Action sociale',
  };
}

// ── Small card (membre 2-col) ─────────────────────────────────────────────────

class _SmallCard extends StatelessWidget {
  const _SmallCard({required this.event});
  final ClubEvent event;

  @override
  Widget build(BuildContext context) {
    final dateLabel = _shortDate(event.startsAt);
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetail, extra: event),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 20, offset: Offset(0, 6))],
        ),
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClubNetworkImage(
              url: event.imageUrl,
              width: double.infinity,
              height: 120,
              borderRadius: BorderRadius.circular(18),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111111),
                  height: 1.25,
                  fontFamily: MuscFonts.text,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                dateLabel,
                style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _shortDate(DateTime dt) {
    final raw = DateFormat('EEE. d MMM., HH:mm', 'fr_FR').format(dt);
    return raw[0].toUpperCase() + raw.substring(1);
  }
}

// ── Bureau event row ──────────────────────────────────────────────────────────

class _BureauEventRow extends StatelessWidget {
  const _BureauEventRow({required this.event});
  final ClubEvent event;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEE. d MMM.', 'fr_FR').format(event.startsAt);
    return GestureDetector(
      onTap: () => context.push(Routes.eventManage, extra: event),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 20, offset: Offset(0, 6))],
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${dateLabel[0].toUpperCase()}${dateLabel.substring(1)}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _Chip(label: 'Publiée', published: true),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

// ── Shared chip ───────────────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.glassmorphism = false, this.published = false});
  final String label;
  final bool glassmorphism;
  final bool published;

  @override
  Widget build(BuildContext context) {
    if (glassmorphism) {
      return Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.white, fontFamily: MuscFonts.text),
        ),
      );
    }
    if (published) {
      return Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: MuscColors.green, borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: MuscFonts.text,
          ),
        ),
      );
    }
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: const Color(0xFFEDEDED), borderRadius: BorderRadius.circular(14)),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF111111),
          fontFamily: MuscFonts.text,
        ),
      ),
    );
  }
}
