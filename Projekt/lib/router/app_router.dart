import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_provider.dart';
import '../views/challenge_view.dart';
import '../views/course_detail_view.dart';
import '../views/courses_view.dart';
import '../views/erklaervideo_view.dart';
import '../views/event_detail_view.dart';
import '../views/events_view.dart';
import '../views/groups_view.dart';
import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/person_detail_view.dart';
import '../views/persons_view.dart';
import '../views/profile_view.dart';
import '../views/register_view.dart';
import '../views/school_years_view.dart';
import '../views/tree_detail_view.dart';
import '../views/tree_view.dart';
import '../views/youtube_channel_detail_view.dart';
import '../views/youtube_channel_view.dart';
import '../widgets/app_shell.dart';

/// Erstellt den Router. Nicht angemeldete Benutzer werden auf die
/// Login-Seite umgeleitet; angemeldete Benutzer können die App nutzen.
GoRouter createAppRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isPublic = path == '/login' || path == '/register';

      if (auth.loading) return null;

      if (!auth.isAuthenticated) {
        return isPublic ? null : '/login';
      }

      // Angemeldete Benutzer haben auf Login/Registrieren nichts verloren.
      if (isPublic) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileView(),
      ),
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
            path: '/school-years',
            name: 'school-years',
            builder: (context, state) => const SchoolYearsView(),
          ),
          GoRoute(
            path: '/groups',
            name: 'groups',
            builder: (context, state) => const GroupsView(),
          ),
          GoRoute(
            path: '/events',
            name: 'events',
            builder: (context, state) => const EventsView(),
            routes: [
              GoRoute(
                path: ':id',
                name: 'event',
                builder: (context, state) => EventDetailView(
                  eventId: state.pathParameters['id']!,
                ),
              ),
            ],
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
            path: '/challenge',
            name: 'challenge',
            builder: (context, state) => const ChallengeView(),
          ),
          GoRoute(
            path: '/erklaervideo',
            name: 'erklaervideo',
            builder: (context, state) => const ErklaervideoView(),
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
          GoRoute(
            path: '/youtube-channel',
            name: 'youtube-channel',
            builder: (context, state) => const YouTubeChannelView(),
            routes: [
              GoRoute(
                path: ':id',
                name: 'youtube-channel-detail',
                builder: (context, state) => YouTubeChannelDetail(
                  channelId: int.parse(state.pathParameters['id']!),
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
}
