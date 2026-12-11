import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../core/storage/preferences.dart';
import '../../events/domain/club_event.dart';
import '../../events/presentation/event_ui.dart';
import '../../posts/presentation/post_ui.dart';

/// Hauteur de la barre d'onglets et marge au-dessus de la zone système.
const _barHeight = 72.0;
const _barGap = 8.0;

/// Espace à laisser sous le contenu des onglets pour que le dernier élément
/// ne soit jamais caché par la barre (instruction 6 du 11 déc.).
double tabBarReservedSpace(BuildContext context) => MediaQuery.of(context).viewPadding.bottom + _barGap + _barHeight + _barGap;

final _shellEventsProvider = StreamProvider.autoDispose<List<ClubEvent>>(
  (ref) => ref.watch(eventRepositoryProvider).watchUpcoming(ref.watch(profileProvider)),
);

/// Coquille des 5 onglets (barre validée le 11 déc., maquettes PropAccueil et
/// PropDefilement) : barre blanche flottante, icône + nom, pastilles rouges,
/// bord à bord, se cache quand on descend et revient quand on remonte.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _tabs = [Routes.home, Routes.news, Routes.matches, Routes.events, Routes.community];
  static const _seenNewsKey = 'tabs.news_seen_at';
  static const _seenEventsKey = 'tabs.events_seen_at';

  bool _barVisible = true;
  int? _lastIndex;

  int _indexFromLocation(String location) {
    for (var i = _tabs.length - 1; i >= 0; i--) {
      if (location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  DateTime _seenAt(String key) {
    final prefs = ref.read(sharedPreferencesProvider);
    final stored = prefs.getInt(key);
    if (stored != null) return DateTime.fromMillisecondsSinceEpoch(stored);
    // Premier lancement : rien n'est « nouveau ».
    final now = DateTime.now();
    prefs.setInt(key, now.millisecondsSinceEpoch);
    return now;
  }

  void _markSeen(int index) {
    final key = switch (index) {
      1 => _seenNewsKey,
      3 => _seenEventsKey,
      _ => null,
    };
    if (key != null) ref.read(sharedPreferencesProvider).setInt(key, DateTime.now().millisecondsSinceEpoch);
  }

  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final atTop = notification.metrics.extentBefore <= 0;
    final show = switch (notification.direction) {
      ScrollDirection.reverse => atTop,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _barVisible || atTop,
    };
    if (show != _barVisible) setState(() => _barVisible = show);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _indexFromLocation(location);
    if (_lastIndex != currentIndex) {
      // On quitte un onglet ou on y arrive : ses nouveautés sont vues, et la
      // barre revient toujours au changement d'onglet.
      if (_lastIndex != null) _markSeen(_lastIndex!);
      _markSeen(currentIndex);
      _lastIndex = currentIndex;
      _barVisible = true;
    }

    final media = MediaQuery.of(context);
    final systemBottom = media.viewPadding.bottom;
    final reduceMotion = media.disableAnimations;

    // Pastille Annonces : annonces publiées depuis la dernière visite.
    final newsSeen = _seenAt(_seenNewsKey);
    final newPosts = ref.watch(postFeedProvider).value?.posts.where((p) => p.publishedAt.isAfter(newsSeen)).length ?? 0;

    // Pastille Événements : événements à venir créés depuis la dernière
    // visite et pas encore répondus (règle à confirmer par Adjiwanou).
    final eventsSeen = _seenAt(_seenEventsKey);
    final overview = ref.watch(attendanceOverviewProvider).value;
    final newEvents =
        ref.watch(_shellEventsProvider).value?.where((e) {
          final created = e.createdAt;
          return !e.isCancelled && created != null && created.isAfter(eventsSeen) && !(overview?.isGoing(e.id) ?? false);
        }).length ??
        0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        extendBody: true,
        body: Stack(
          children: [
            MediaQuery(
              data: media.copyWith(padding: media.padding.copyWith(bottom: tabBarReservedSpace(context))),
              child: NotificationListener<UserScrollNotification>(onNotification: _onScroll, child: widget.child),
            ),
            // Dégradé blanc sous la barre jusqu'en bas : couvre la zone système.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: systemBottom + _barGap + _barHeight / 2,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00FFFFFF), Colors.white],
                      stops: [0, 0.4],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: systemBottom + _barGap,
              child: AnimatedSlide(
                offset: _barVisible ? Offset.zero : Offset(0, (systemBottom + _barGap + _barHeight + 24) / _barHeight),
                duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: AppTabBar(
                  currentIndex: currentIndex,
                  badges: [0, newPosts, 0, newEvents, 0],
                  onTap: (i) {
                    if (i != currentIndex) {
                      context.go(_tabs[i]);
                    } else if (!_barVisible) {
                      setState(() => _barVisible = true);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre d'onglets partagée (5 onglets).
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.currentIndex, required this.onTap, this.badges = const [0, 0, 0, 0, 0]});

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Nombre affiché en pastille pour chaque onglet (0 = pas de pastille).
  final List<int> badges;

  static const _labels = ['Accueil', 'Annonces', 'Matchs', 'Événements', 'Communauté'];
  static const _icons = [
    Icons.home_outlined,
    Icons.article_outlined,
    Icons.sports_soccer_outlined,
    Icons.calendar_month_outlined,
    Icons.group_outlined,
  ];
  static const _activeIcons = [
    Icons.home_rounded,
    Icons.article_rounded,
    Icons.sports_soccer_rounded,
    Icons.calendar_month_rounded,
    Icons.group_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _barHeight,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 10))],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: _TabItem(
                label: _labels[i],
                icon: i == currentIndex ? _activeIcons[i] : _icons[i],
                active: i == currentIndex,
                badge: i == currentIndex ? 0 : badges[i],
                onTap: () => onTap(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.label, required this.icon, required this.active, required this.badge, required this.onTap});

  final String label;
  final IconData icon;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  static const _activeColor = Color(0xFF9B1117);
  static const _idleColor = Color(0xFF333333);

  @override
  Widget build(BuildContext context) {
    final color = active ? _activeColor : _idleColor;
    final news = badge == 1 ? '1 nouveau' : '$badge nouveaux';
    return Semantics(
      button: true,
      selected: active,
      label: badge > 0 ? '$label, $news' : label,
      excludeSemantics: true,
      child: Material(
        color: active ? const Color(0xFFFDECEC) : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, size: 24, color: color),
                    if (badge > 0)
                      Positioned(
                        left: 18,
                        top: -8,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC4161C),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badge > 9 ? '9+' : '$badge',
                            style: const TextStyle(fontSize: 11, height: 1, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
