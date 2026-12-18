import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _paths = [
    '/',
    '/courses',
    '/school-years',
    '/events',
    '/tree',
    '/challenge',
    '/erklaervideo',
    '/persons',
    '/groups',
    '/youtube-channel',
    '/profile',
  ];

  static const _destinations = [
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard),
    (icon: Icons.school_outlined, selected: Icons.school),
    (icon: Icons.calendar_month_outlined, selected: Icons.calendar_month),
    (icon: Icons.event_outlined, selected: Icons.event),
    (icon: Icons.account_tree_outlined, selected: Icons.account_tree),
    (icon: Icons.quiz_outlined, selected: Icons.quiz),
    (icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome),
    (icon: Icons.people_outline, selected: Icons.people),
    (icon: Icons.groups_outlined, selected: Icons.groups),
    (icon: Icons.video_library_outlined, selected: Icons.video_library),
    (icon: Icons.person_outline, selected: Icons.person),
  ];

  List<String> _labels(BuildContext context) {
    final l = context.l10n;
    return [
      l.navHome,
      l.navCourses,
      l.navSchoolYears,
      l.navEvents,
      l.navKnowledge,
      l.navChallenge,
      l.navExplainerVideo,
      l.navPersons,
      l.navGroups,
      l.navYouTubeChannel,
      l.navProfile,
    ];
  }

  int _indexFor(String location) {
    if (location.startsWith('/courses')) return 1;
    if (location.startsWith('/school-years')) return 2;
    if (location.startsWith('/events')) return 3;
    if (location.startsWith('/tree')) return 4;
    if (location.startsWith('/challenge')) return 5;
    if (location.startsWith('/erklaervideo')) return 6;
    if (location.startsWith('/persons')) return 7;
    if (location.startsWith('/groups')) return 8;
    if (location.startsWith('/youtube-channel')) return 9;
    if (location.startsWith('/profile')) return 10;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _indexFor(location);
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 900;
    final extendedRail = width >= 1280;
    final labels = _labels(context);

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
                for (var i = 0; i < _destinations.length; i++)
                  NavigationRailDestination(
                    icon: Icon(_destinations[i].icon),
                    selectedIcon: Icon(_destinations[i].selected),
                    label: Text(labels[i]),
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
          for (var i = 0; i < _destinations.length; i++)
            NavigationDestination(
              icon: Icon(_destinations[i].icon),
              selectedIcon: Icon(_destinations[i].selected),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}
