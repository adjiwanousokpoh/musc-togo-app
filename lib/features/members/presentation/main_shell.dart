import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _tabs = [
    Routes.home,
    Routes.news,
    Routes.matches,
    Routes.events,
    Routes.community,
  ];

  int _indexFromLocation(String location) {
    for (var i = _tabs.length - 1; i >= 0; i--) {
      if (location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _indexFromLocation(location);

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
            // Ajoute un padding bas pour que le contenu ne passe pas derrière
            // le menu flottant ni la barre système du téléphone.
            MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: MediaQuery.of(context).padding.copyWith(
                  bottom: MediaQuery.of(context).padding.bottom + 76 + 20 + 8,
                ),
              ),
              child: widget.child,
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 20 + MediaQuery.of(context).padding.bottom,
              child: _BottomTabBar(
                currentIndex: currentIndex,
                onTap: (i) {
                  if (i != currentIndex) context.go(_tabs[i]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomTabBar extends StatelessWidget {
  const _BottomTabBar({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _labels = ['Accueil', 'Annonces', 'Matchs', 'Événements', 'Communauté'];
  static const _icons = [
    Icons.home_rounded,
    Icons.article_outlined,
    Icons.sports_soccer_rounded,
    Icons.event_rounded,
    Icons.people_rounded,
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
            onTap: () => onTap(i),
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
