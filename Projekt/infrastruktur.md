# Bildungsprogramm App – Infrastruktur-Dokumentation

Technische Referenz für das Flutter-Projekt `Projekt/` und seine Anbindung an
die REST-API des Backends.

---

## 1. Projekt-Übersicht

| Feld | Wert |
|------|------|
| **Name** | `bildungsprogramm_app` |
| **Beschreibung** | Flutter-App für das Bildungsprogramm |
| **Version** | `1.0.0+1` |
| **SDK** | Dart `>=3.0.0 <4.0.0` |
| **Verzeichnis** | `Projekt/` im Repository |
| **Plattformen** | Android, iOS, Web, Desktop (Flutter-Standard) |
| **Backend** | REST-API unter `/api/…` (siehe `../Backend/README.md`) |

---

## 2. Verzeichnisstruktur

```
Projekt/
├── .gitignore                  # Build-Artefakte, IDE-Dateien
├── .metadata                   # Flutter-Metadaten
├── analysis_options.yaml       # Lint-Regeln (deprecated_member_use ignoriert)
├── pubspec.yaml                # Abhängigkeiten, Assets, Version
├── README.md                   # Einstieg & Schnellstart
├── infrastruktur.md            # Diese Datei
├── android/                    # Android-Plattformprojekt
├── ios/                        # iOS-Plattformprojekt
├── web/                        # Web-Plattformprojekt
├── assets/images/              # Hero-, Community- und Event-Bilder
├── lib/
│   ├── main.dart               # runApp + Locale-Initialisierung
│   ├── app.dart                # MaterialApp.router, Provider, Theme
│   ├── router/app_router.dart  # go_router-Routen + ShellRoute
│   ├── config/api_config.dart  # Basis-URL (dart-define-fähig)
│   ├── models/                 # Datenmodelle + JSON-Helfer
│   ├── services/               # Dio-Client + Services pro Domäne
│   ├── views/                  # Screens
│   ├── widgets/                # Wiederverwendbare Komponenten
│   └── utils/                  # Theme + Formatter
└── test/
    ├── models_test.dart        # Parsing- und Formatierungstests
    └── widget_test.dart        # Widget-Tests
```

### Ordner im Detail

| Ordner | Zweck |
|--------|-------|
| `lib/config/` | Zentrale API-Konfiguration |
| `lib/models/` | Datenmodelle, defensive JSON-Konvertierung |
| `lib/services/` | API-Zugriff (Kurse, Events, Personen, Baum, Stats, Anmeldungen, Feedback) |
| `lib/views/` | Vollständige Bildschirme |
| `lib/widgets/` | Karten, Chips, Shell, Async-/Fehler-/Leerzustände |
| `lib/utils/` | `AppTheme`, `Fmt` (Datum, Zahl, Status-Labels) |

---

## 3. Abhängigkeiten (pubspec.yaml)

### Runtime

| Paket | Version | Zweck |
|-------|---------|-------|
| `flutter` | SDK | Basis-Framework |
| `provider` | `^6.1.2` | Service-Bereitstellung per `Provider` |
| `go_router` | `^14.0.0` | Declarative Navigation & Deep Links |
| `dio` | `^5.4.0` | HTTP-Client für die REST-API |
| `intl` | `^0.19.0` | Deutsche Datums-/Zahlenformatierung |

### Dev

| Paket | Version | Zweck |
|-------|---------|-------|
| `flutter_test` | SDK | Widget- & Unit-Tests |
| `flutter_lints` | `^4.0.0` | Statische Analyse |

```bash
cd Projekt
flutter pub get
```

---

## 4. API-Anbindung

### Basis-URL (`lib/config/api_config.dart`)

| Ziel | Standard-URL |
|------|--------------|
| Web / Desktop | `http://localhost:8000` |
| Android-Emulator | `http://10.0.2.2:8000` |

Überschreiben:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

### Antwortformat

```json
{ "data": […], "meta": { "total": 8, "limit": 100, "offset": 0 } }
```

Fehler:

```json
{ "error": { "code": "validation_error", "message": "…" } }
```

`ApiClient` mappt Netzwerk-/HTTP-Fehler auf `ApiException` mit lesbarer
deutscher Meldung.

### Services

| Service | Endpunkte |
|---------|-----------|
| `StatsService` | `/api/stats` |
| `CourseService` | `/api/courses`, `/api/courses/:id` |
| `EventService` | `/api/events`, `/api/events/:id` |
| `TreeService` | `/api/tree`, `/api/tree/:id` |
| `PersonService` | `/api/persons`, `/api/persons/:id` |
| `RegistrationService` | `/api/registrations` (GET/POST/PATCH/DELETE) |
| `FeedbackService` | `/api/feedback` (GET/POST) |

---

## 5. Architektur

### Schichten

| Schicht | Pfad | Aufgabe |
|---------|------|---------|
| Views | `lib/views/` | Screens, laden Daten über Services |
| Widgets | `lib/widgets/` | Präsentation, `AsyncView` für Zustände |
| Services | `lib/services/` | API-Aufrufe, Mapping auf Modelle |
| Models | `lib/models/` | Typsichere DTOs, defensives Parsing |
| Config/Utils | `lib/config/`, `lib/utils/` | URL, Theme, Formatter |

### Navigation

`go_router` mit einer `ShellRoute`:

| Pfad | Screen |
|------|--------|
| `/` | Dashboard |
| `/courses`, `/courses/:id` | Kursliste, Kursdetails |
| `/events` | Veranstaltungen |
| `/tree`, `/tree/:id` | Wissensbaum, Knoten |
| `/persons`, `/persons/:id` | Personen, Personendetails |

Ab 900 px Breite erscheint eine `NavigationRail` (ab 1280 px erweitert),
darunter eine `NavigationBar`.

### Zustände

- Services werden über `provider` in `app.dart` bereitgestellt.
- Screens halten jeweils ein `Future` im State und rendern es über `AsyncView`.
- `AsyncView` zeigt Ladeindikator, `ErrorView` (mit Retry) oder `EmptyState`.

---

## 6. Build-Konfiguration

### analysis_options.yaml

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude: [build/**, android/**, ios/**, web/**]
  errors:
    # Flutter 3.50 verweist auf package:material_ui (noch nicht im SDK)
    deprecated_member_use: ignore

linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: false
```

### Assets

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

Verwendet werden die Bilder aus `../assets/images/` (Hero, Community,
Eltern-Event).

---

## 7. Voraussetzungen

| Komponente | Version | Hinweis |
|------------|---------|---------|
| Flutter SDK | >= 3.0.0 (getestet mit 3.50.2) | https://flutter.dev |
| Dart SDK | >= 3.0.0 | im Flutter SDK enthalten |
| Docker + Compose | aktuell | für das Backend |
| Xcode | 15+ | iOS (macOS) |
| Android Studio | aktuell | Android |

```bash
git clone https://github.com/flutter/flutter.git -b stable --depth 1 ~/flutter
export PATH="$HOME/flutter/bin:$PATH"
flutter doctor
```

---

## 8. Befehle

### Entwicklung

| Befehl | Beschreibung |
|--------|--------------|
| `flutter pub get` | Abhängigkeiten installieren |
| `flutter run` | App auf Gerät/Emulator starten |
| `flutter run -d chrome` | Web-Version starten |
| `flutter run -d web-server --web-port 3000` | Web ohne Browser-Start |

### Build

| Befehl | Ausgabe |
|--------|---------|
| `flutter build web --release` | `build/web/` |
| `flutter build apk` | Release-APK |
| `flutter build appbundle` | AAB für Play Store |
| `flutter build ios` | iOS-Archiv (macOS) |
| `flutter build linux --release` | Linux-Desktop |
| `flutter build windows --release` | Windows-Desktop |

### Qualität

| Befehl | Beschreibung |
|--------|--------------|
| `flutter analyze` | Statische Analyse |
| `flutter test` | Alle Tests |
| `flutter test test/models_test.dart` | nur Modelltests |
| `flutter test --coverage` | Coverage erzeugen |

---

## 9. Tests

| Datei | Inhalt |
|-------|--------|
| `test/models_test.dart` | `Course`, `KnowledgeNode`, `Fmt` (Datum, Dauer, Status, Alter) |
| `test/widget_test.dart` | `StatCard`, `EmptyState` |

Aktueller Stand: 7 Tests, alle grün.

---

## 10. Häufige Aufgaben

### Neuen Screen anlegen

1. Datei in `lib/views/` erstellen.
2. Route in `lib/router/app_router.dart` ergänzen.
3. Bei Bedarf Navigationseintrag in `lib/widgets/app_shell.dart`.

### Neues Model anlegen

1. Datei in `lib/models/` erstellen (mit `json_utils.dart`).
2. In `lib/models/models.dart` exportieren.
3. Service-Methode in `lib/services/` ergänzen.

### Neue Abhängigkeit

```bash
flutter pub add <paket>
```

### Assets hinzufügen

1. Datei nach `assets/images/` kopieren.
2. Ggf. `pubspec.yaml` anpassen (Verzeichnis ist bereits eingetragen).
3. `flutter pub get`, dann `Image.asset('assets/images/…')`.

---

## 11. Troubleshooting

| Problem | Lösung |
|---------|--------|
| `Flutter not found` | `export PATH="$HOME/flutter/bin:$PATH"` |
| `pub get failed` | `flutter clean && flutter pub get` |
| API nicht erreichbar | Backend starten, `curl localhost:8000/api/health` |
| CORS-Fehler im Web | Nginx-Header prüfen (`Backend/nginx/default.conf`) |
| Android-Emulator erreicht API nicht | `10.0.2.2` statt `localhost` nutzen |
| Xcode-Buildfehler | `pod install` in `ios/` |
| Android-Buildfehler | `./gradlew clean` in `android/` |

```bash
flutter clean
flutter pub cache repair
flutter doctor -v
flutter devices
```

---

*Zuletzt aktualisiert: 2026-12-09*
*Projekt: bildungsprogramm_app | Version: 1.0.0+1*
