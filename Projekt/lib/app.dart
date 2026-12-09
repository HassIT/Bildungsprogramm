import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'router/app_router.dart';
import 'services/services.dart';
import 'utils/utils.dart';

class BildungsprogrammApp extends StatelessWidget {
  const BildungsprogrammApp({super.key, this.apiClient});

  /// Optionaler Client für Tests (z. B. mit Dio-Mock).
  final ApiClient? apiClient;

  @override
  Widget build(BuildContext context) {
    final client = apiClient ?? ApiClient();

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: client),
        Provider<CourseService>(create: (_) => CourseService(client)),
        Provider<EventService>(create: (_) => EventService(client)),
        Provider<PersonService>(create: (_) => PersonService(client)),
        Provider<TreeService>(create: (_) => TreeService(client)),
        Provider<StatsService>(create: (_) => StatsService(client)),
        Provider<RegistrationService>(create: (_) => RegistrationService(client)),
        Provider<FeedbackService>(create: (_) => FeedbackService(client)),
      ],
      child: MaterialApp.router(
        title: 'Bildungsprogramm',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
      ),
    );
  }
}
