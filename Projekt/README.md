# Bildungsprogramm App

Flutter-App für das Bildungsprogramm – Dashboard, Kurse, Veranstaltungen,
Wissensbaum und Personen, angebunden an die REST-API des Backends.

## Projektstruktur

```
Projekt/
├── android/          # Android-Plattform
├── ios/              # iOS-Plattform
├── web/              # Web-Plattform
├── assets/images/    # Bilder (Hero, Community, Eltern-Event)
├── lib/
│   ├── main.dart     # Einstiegspunkt + Locale-Initialisierung
│   ├── app.dart      # MaterialApp.router, Provider, Theme
│   ├── router/       # go_router-Routen
│   ├── config/       # API-Basis-URL
│   ├── models/       # Typisierte Datenmodelle + JSON-Parsing
│   ├── services/     # Dio-Client und Services pro Domäne
│   ├── views/        # Screens (Dashboard, Kurse, Events, Baum, Personen)
│   ├── widgets/      # Wiederverwendbare UI-Komponenten
│   └── utils/        # Theme, Formatter
├── test/             # Modell- und Widget-Tests
└── pubspec.yaml
```

## Erste Schritte

1. **Flutter installieren**: https://flutter.dev/docs/get-started/install
2. **Backend starten** (siehe `../Backend/README.md`):
   ```bash
   cd ../Backend && docker compose up -d --build && ./scripts/migrate.sh
   ```
3. **Abhängigkeiten installieren**:
   ```bash
   flutter pub get
   ```
4. **App starten**:
   ```bash
   flutter run                  # Emulator/Gerät
   flutter run -d chrome        # Web
   ```

### API-Basis-URL

Standard: `http://localhost:8000` (Web/Desktop) bzw. `http://10.0.2.2:8000`
(Android-Emulator). Überschreiben:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

> Ist der Gateway-Port `8000` lokal belegt, in `../Backend/.env`
> `API_PORT=8008` setzen und die App mit
> `--dart-define=API_BASE_URL=http://localhost:8008` starten.

## Tests & Qualität

### Schneller Start

```bash
./scripts/run-tests.sh   # Analyse + alle Unit-Tests
```

### Einzelschritte

```bash
flutter analyze --no-pub              # Statische Analyse
flutter test --no-pub                 # Alle Unit-Tests
flutter test test/path/to/test.dart   # Einzeltest
```

### Test-Struktur

| Datei | Testet |
|-------|--------|
| `test/json_utils_test.dart` | JSON-Helfer (`readString`, `readInt`, `readBool`, `readDate`, `asMap`, `asMapList`) |
| `test/auth_user_test.dart` | `AuthUser` (displayName, Default-Rollen, toMap) |
| `test/person_test.dart` | `Person`, `FamilyMember`, `PersonRegistration` |
| `test/registration_test.dart` | `Registration`, `Feedback` |
| `test/course_event_test.dart` | `CourseEvent` (utilisation, Status-Flags, toJson) |
| `test/knowledge_node_test.dart` | `KnowledgeNode`, `YoutubeVideo`, `CommunityNote`, `TreePathItem` |
| `test/learning_material_test.dart` | `LearningMaterial` |
| `test/feedback_summary_test.dart` | `FeedbackSummary` |
| `test/widget_test.dart` | `StatCard`, `EmptyState` Widgets |

### Geolocation-Tests

Die Geolocation-Funktionalität (Standortabfrage, Berechtigungsanfrage,
Geolocation-Speicherung) wird im `auth_service_test.dart` abgedeckt.

## Architektur-Hinweise

- **State**: `provider` stellt API-Services bereit; Screens laden per `Future`.
- **Navigation**: `go_router` mit `ShellRoute` für NavigationBar/NavigationRail.
- **Fehler**: `AsyncView` zeigt Lade-, Fehler- und Leerzustände einheitlich.
- **Modelle**: defensive JSON-Helfer in `lib/models/json_utils.dart`.

## Lizenz

Alle Rechte vorbehalten.
