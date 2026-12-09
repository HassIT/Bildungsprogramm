import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../views/course_detail_view.dart';
import '../views/courses_view.dart';
import '../views/events_view.dart';
import '../views/home_view.dart';
import '../views/person_detail_view.dart';
import '../views/persons_view.dart';
import '../views/tree_detail_view.dart';
import '../views/tree_view.dart';
import '../widgets/app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const HomeView(),
        ),
        GoRoute(
          path: '/courses',
          name: 'courses',
          builder: (context, state) => const CoursesView(),
          routes: [
            GoRoute(
              path: ':id',
              name: 'course',
              builder: (context, state) => CourseDetailView(
                courseId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/events',
          name: 'events',
          builder: (context, state) => const EventsView(),
        ),
        GoRoute(
          path: '/tree',
          name: 'tree',
          builder: (context, state) => const TreeView(),
          routes: [
            GoRoute(
              path: ':id',
              name: 'tree-node',
              builder: (context, state) => TreeDetailView(
                nodeId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/persons',
          name: 'persons',
          builder: (context, state) => const PersonsView(),
          routes: [
            GoRoute(
              path: ':id',
              name: 'person',
              builder: (context, state) => PersonDetailView(
                personId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Seite nicht gefunden')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.explore_off_outlined, size: 56),
          const SizedBox(height: 16),
          Text('Unbekannter Pfad: ${state.uri.path}'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Zur Startseite'),
          ),
        ],
      ),
    ),
  ),
);
