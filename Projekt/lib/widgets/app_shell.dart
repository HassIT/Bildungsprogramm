import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _paths = [
    '/',
    '/courses',
    '/events',
    '/tree',
    '/erklaervideo',
    '/persons',
    '/youtube-channel',
    '/profile',
  ];

  static const _destinations = [
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: 'Start'),
    (icon: Icons.school_outlined, selected: Icons.school, label: 'Kurse'),
    (icon: Icons.event_outlined, selected: Icons.event, label: 'Events'),
    (icon: Icons.account_tree_outlined, selected: Icons.account_tree, label: 'Wissen'),
    (icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome, label: 'Erklärvideo'),
    (icon: Icons.people_outline, selected: Icons.people, label: 'Personen'),
    (icon: Icons.video_library_outlined, selected: Icons.video_library, label: 'YouTube-Kanal'),
    (icon: Icons.person_outline, selected: Icons.person, label: 'Profil'),
  ];

  int _indexFor(String location) {
    if (location.startsWith('/courses')) return 1;
    if (location.startsWith('/events')) return 2;
    if (location.startsWith('/tree')) return 3;
    if (location.startsWith('/erklaervideo')) return 4;
    if (location.startsWith('/persons')) return 5;
    if (location.startsWith('/youtube-channel')) return 6;
    if (location.startsWith('/profile')) return 7;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _indexFor(location);
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 900;
    final extendedRail = width >= 1280;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extendedRail,
              selectedIndex: index,
              onDestinationSelected: (i) => context.go(_paths[i]),
              labelType: extendedRail
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Icon(
                  Icons.school_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
              ),
              destinations: [
                for (final destination in _destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selected),
                    label: Text(destination.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_paths[i]),
        destinations: [
          for (final destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selected),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
