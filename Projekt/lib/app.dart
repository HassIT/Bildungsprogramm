import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'router/app_router.dart';
import 'services/auth_provider.dart';
import 'services/auth_service.dart';
import 'services/services.dart';
import 'services/locale_provider.dart';
import 'l10n/l10n.dart';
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
        ChangeNotifierProvider<LocaleProvider>(create: (_) => LocaleProvider()),
        ChangeNotifierProvider<ContentLanguageProvider>(
          create: (_) => ContentLanguageProvider(),
        ),
        Provider<CourseService>(create: (_) => CourseService(client)),
        Provider<EventService>(create: (_) => EventService(client)),
        Provider<PersonService>(create: (_) => PersonService(client)),
        Provider<TreeService>(create: (_) => TreeService(client)),
        Provider<ErklaervideoService>(create: (_) => ErklaervideoService(client)),
        Provider<StatsService>(create: (_) => StatsService(client)),
        Provider<RegistrationService>(create: (_) => RegistrationService(client)),
        Provider<BookingService>(create: (_) => BookingService(client)),
        Provider<DeputyService>(create: (_) => DeputyService(client)),
        Provider<ChallengeService>(create: (_) => ChallengeService(client)),
        Provider<GroupService>(create: (_) => GroupService(client)),
        Provider<SchoolYearService>(create: (_) => SchoolYearService(client)),
        Provider<FeedbackService>(create: (_) => FeedbackService(client)),
        Provider<YouTubeChannelService>(create: (_) => YouTubeChannelService(client)),
        Provider<AuthService>(create: (_) => AuthService(client)),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(AuthService(client))..init(),
        ),
      ],
      child: const _AppRouter(),
    );
  }
}

/// Baut den Router mit dem aktuellen Auth-Zustand auf.
class _AppRouter extends StatefulWidget {
  const _AppRouter();

  @override
  State<_AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<_AppRouter> {
  late final AuthProvider _auth;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    _router = createAppRouter(_auth);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
