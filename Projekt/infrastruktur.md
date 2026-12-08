# Bildungsprogramm App – Infrastruktur-Dokumentation

Diese Datei enthält alle technischen Informationen zur Infrastruktur des Flutter-Projekts.

---

## 1. Projekt-Übersicht

| Feld | Wert |
|------|------|
| **Name** | `bildungsprogramm_app` |
| **Beschreibung** | Flutter-App für das Bildungsprogramm |
| **Version** | `1.0.0+1` |
| **SDK** | Dart `>=3.0.0 <4.0.0` |
| **Verzeichnis** | `Projekt/` im Repository |

---

## 2. Verzeichnisstruktur

```
Projekt/
├── .gitignore                  # Git-Auschlussregeln (Build-Ordner, Logs, IDE)
├── .metadata                   # Flutter-Metadaten
├── analysis_options.yaml       # Lint- & Code-Qualitätsregeln
├── pubspec.yaml                # Abhängigkeiten, Assets, Versionsnummer
├── README.md                   # Projektbeschreibung & Einleitung
├── android/                    # Android-Plattform-Spezifik
│   └── .gitkeep                # Platzhalter bis Android-Code generiert wird
├── ios/                        # iOS-Plattform-Spezifik
│   └── .gitkeep                # Platzhalter bis iOS-Code generiert wird
├── assets/                     # Statische Dateianhänge
│   ├── images/                 # Bilder (Logos, Icons, Hintergründe)
│   └── fonts/                  # Benutzerschriften
├── lib/                        # Quellcode (Dart)
│   ├── main.dart               # Einstiegspunkt – runApp()
│   ├── models/                 # Datenmodelle & DTOs
│   ├── services/               # Business Logik & API-Clients
│   ├── utils/                  # Hilfsfunktionen (Formatter, Extensions)
│   ├── views/                  # UI-Screens (Stateless/Stateful Widgets)
│   └── widgets/                # Wiederverwendbare Komponenten
├── test/                       # Automatisierte Tests
│   └── widget_test.dart        # Basis-Widget-Test
└── Bild/                       # Weitere Bilder (optional)
```

### Ordner im Detail

| Ordner | Zweck |
|--------|-------|
| `lib/` | Hauptsource-Ordner – enthält den gesamten Dart-Code |
| `lib/models/` | Datenmodelle, Serialisierung, DTOs |
| `lib/services/` | API-Clients, Datenbank-Zugriff, Business Logik |
| `lib/views/` | Vollständige Bildschirme (Routes) |
| `lib/widgets/` | Kleine, wiederverwendbare Widgets |
| `lib/utils/` | Extension Methods, Helper, Formatter |
| `test/` | Unit- & Widget-Tests |
| `assets/` | Nicht-kompilierte Dateien (Bilder, Fonts, JSON) |

---

## 3. Abhängigkeiten (pubspec.yaml)

### Runtime-Abhängigkeiten

| Paket | Version | Zweck |
|-------|---------|-------|
| `flutter` | SDK | Basis-Framework |
| `provider` | `^6.1.2` | State Management (ChangeNotifier) |
| `go_router` | `^14.0.0` | Declarative Navigation & Routing |
| `dio` | `^5.4.0` | HTTP-Client für API-Requests |
| `intl` | `^0.19.0` | Datums-/Zahlenformatierung (i18n) |
| `uuid` | `^4.3.3` | Generierung von UUIDs |

### Dev-Dependencies

| Paket | Version | Zweck |
|-------|---------|-------|
| `flutter_test` | SDK | Widget- & Integrationstests |
| `flutter_lints` | `^4.0.0` | Static Code Analysis |

### Abhängigkeiten installieren

```bash
cd Projekt
flutter pub get
```

---

## 4. Build-Konfiguration

### analysis_options.yaml

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true          # const wo möglich
    prefer_const_literals_to_create_immutables: true
    avoid_print: false                        # print() in Debug OK
```

### pubspec.yaml – Flutter-Abschnitt

```yaml
flutter:
  uses-material-design: true                # Material Icons aktiviert
  assets:
    - assets/images/                        # Bilder-Verzeichnis
    - assets/fonts/                         # Fonts-Verzeichnis
```

---

## 5. Environment / Voraussetzungen

| Komponente | Mindestversion | Hinweis |
|------------|---------------|---------|
| Flutter SDK | >= 3.0.0 | [Installationsguide](https://flutter.dev/docs/get-started/install) |
| Dart SDK | >= 3.0.0 | Wird mit Flutter mitgeliefert |
| Xcode | 15+ | Für iOS-Builds (macOS) |
| Android Studio / cmdline-tools | Aktuell | Für Android-Builds |
| Node.js | optional | Falls CocoaPods/Gradle Extras benötigt |

### Environment-Setup (Linux)

```bash
# Flutter SDK herunterladen & entpacken
git clone https://github.com/flutter/flutter.git -b stable --depth 1 ~/flutter
export PATH="$HOME/flutter/bin:$HOME/flutter/bin/cache/dart-sdk/bin:$PATH"

# Installation prüfen
flutter doctor
```

---

## 6. Build-Skripte & Befehle

### Entwicklung

| Befehl | Beschreibung |
|--------|-------------|
| `flutter pub get` | Abhängigkeiten installieren |
| `flutter run` | App auf verbundenem Gerät starten |
| `flutter run -d chrome` | Web-Version starten |
| `flutter run -d <device>` | Auf spezifischem Gerät starten |

### Build

| Befehl | Ausgabe |
|--------|---------|
| `flutter build apk` | Release-APK → `build/app/outputs/flutter-apk/` |
| `flutter build appbundle` | AAB für Play Store |
| `flutter build ios` | iOS-Archiv (macOS) |
| `flutter build ios --release --no-codesign` | Debug-Build für Simulator |
| `flutter build web --release` | Web-Build → `build/web/` |
| `flutter build linux --release` | Desktop Linux |
| `flutter build windows --release` | Desktop Windows |

### Code-Qualität

| Befehl | Beschreibung |
|--------|-------------|
| `flutter analyze` | Statische Analyse (Lint-Checks) |
| `flutter analyze --fatal-infos` | Build bei Infos fehlschlagen lassen |
| `flutter test` | Unit- & Widget-Tests |
| `flutter test --coverage` | Test-Coverage generieren |

---

## 7. Architektur-Entscheidungen

### State Management
- **Provider** (`^6.1.2`) – Lightweight, von Flutter-Team empfohlen
- Pattern: `ChangeNotifier` + `ChangeNotifierProvider`

### Navigation
- **go_router** (`^14.0.0`) – Declarative, URL-basiertes Routing
- Ermöglicht Deep Linking & Web-Support

### Architektur-Muster
- **Clean Architecture (vereinfacht)**
  - `lib/models/` – Datenmodelle
  - `lib/services/` – Business Logik & Datenzugriff
  - `lib/views/` – Presentation Layer
  - `lib/widgets/` – Wiederverwendbare UI-Komponenten
  - `lib/utils/` – Extensions & Helper

### Konventionen

| Regel | Detail |
|-------|--------|
| Benennung | `camelCase` für Variablen/Functions |
| Klassen | `PascalCase` |
| Dateinamen | `snake_case` |
| Imports | relative Pfade ab `lib/` |
| Widgets | Stateless bevorzugen, nur bei Notwendigkeit Stateful |

---

## 8. CI / CD (geplant)

### Mögliche Pipelines

#### GitHub Actions (`./.github/workflows/`)

```yaml
name: Flutter CI
on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dart-lang/setup-dart@v1
      - run: flutter pub get
      - run: flutter analyze

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: flutter pub get
      - run: flutter test
```

### Manuelles Deploy

| Plattform | Prozess |
|-----------|---------|
| **Google Play** | `flutter build appbundle` → Play Console hochladen |
| **App Store** | `flutter build ios` → Xcode Archive → App Store Connect |
| **Web** | `flutter build web` → Firebase Hosting / Netlify / Eigener Server |
| **Desktop** | `flutter build linux/windows` → Installer generieren |

---

## 9. Wichtige Pfade

| Pfad | Inhalt |
|------|--------|
| `lib/main.dart` | App-Einstieg – `void main() { runApp(...) }` |
| `pubspec.yaml` | Alle Abhängigkeiten & Build-Konfiguration |
| `analysis_options.yaml` | Lint-Regeln |
| `.gitignore` | Build-Artefakte, IDE-Files |
| `.metadata` | Flutter-Interner Metadaten-Block |
| `android/` | Android-Gradle-Build (nach `flutter create` gefüllt) |
| `ios/` | iOS Xcode-Projekt (nach `flutter create` gefüllt) |

---

## 10. Häufige Aufgaben

### Neues Widget anlegen
```
lib/widgets/mein_widget.dart
```

### Neuen Screen anlegen
```
lib/views/mein_screen.dart
```

### Neue Abhängigkeit
```bash
flutter pub add <paket>
# oder manuell in pubspec.yaml und dann:
flutter pub get
```

### Assets hinzufügen
1. Datei in `assets/` kopieren
2. In `pubspec.yaml` unter `flutter > assets` auflisten
3. `flutter pub get` ausführen
4. Zugriff: `AssetImage('assets/...')`

---

## 11. Troubleshooting

| Problem | Lösung |
|---------|--------|
| `Flutter not found` | `export PATH` setzen – s.o. Environment |
| `pub get failed` | `flutter clean` + `flutter pub get` |
| `Xcode build failed` | `pod install` im iOS-Ordner |
| `Android build failed` | `./gradlew clean` im android/ Ordner |
| `Hot Reload funktioniert nicht` | `r` statt `R` drücken – volle Neustart mit `q` |

### Nützliche Commands

```bash
flutter clean                           # Cache leeren
flutter pub cache repair                # Pakete neu installieren
flutter doctor -v                       # Detaillierte Diagnose
flutter devices                         # Verbundene Geräte
```

---

*Zuletzt aktualisiert: 2026-01-01*
*Projekt: bildungsprogramm_app | Version: 1.0.0+1*
