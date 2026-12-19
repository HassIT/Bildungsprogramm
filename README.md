# 🎓 Bildungsprogramm

> Ein Bild sagt mehr als 1000 Worte

![Ein Bild sagt mehr als 1000 Worte](assets/images/1BildSagtMehrAls1000Worte.jpg)

> **⚠️ Wichtig für KI-Agenten – Arbeitsbereich**
>
> - **Nur im Projektordner arbeiten:** `/home/stefan/Dokumente/workspace/cody-memory-heap/workspace/Bildungsprogramm`
> - **Außerhalb des Projekts ist nur `/tmp` erlaubt** (für temporäre Hilfsdateien).
> - **Nicht außerhalb des Projekts eingreifen:** keine Systemdateien, Home-Dateien, systemd-Dienste oder fremden Prozesse ändern/stoppen.
> - **Nicht einfach fremde Dienste beenden**, auch wenn ein Port belegt ist. Erst prüfen, wem der Port gehört, und bei Konflikten nachfragen.
> - **Docker/Backend:** Nur den Projekt-Stack bearbeiten, niemals andere Container oder Dienste stoppen.
> - **Gilt auch für Neustarts:** App/Container nur mit den Projektmitteln neu starten; vorher prüfen, ob der Port frei ist.

## Inhaltsverzeichnis

1. [Über dieses Projekt](#1-über-dieses-projekt)
2. [Projektstruktur](#2-projektstruktur)
3. [Konzept & Idee](#3-konzept--idee)
4. [Eltern-Aktivierung](#4-eltern-aktivierung)
5. [Technische Architektur](#5-technische-architektur)
6. [App-Projekt (`Projekt/`)](#6-app-projekt-projekt)
7. [Backend (`Backend/`)](#7-backend-backend)
8. [Installation-Skripte (`install/`)](#8-installation-skripte-install)
9. [Assets](#9-assets)
10. [Schnellstart](#10-schnellstart)
11. [Referenzen](#11-referenzen)

---

## 1. Über dieses Projekt

Da ich mich gerade selbst in die Welt der KI einarbeite, habe ich diese hier mal als Motivations-
schub genutzt, um dieses Projekt vom Fleck zu bekommen. Warum? Weil meine Gedanken dazu zahlreich
sind (ein echtes Gedankenvolk, mancher könnte sogar von einer Gedankenschwarm sagen), ich sie aber
auch gerne teilen möchte.

Also: Hier findet ihr meine Gedanken, Experimente und Erkenntnisse. Sie sind offen für alle,
die mitreden, anknüpfen oder das Ganze vielleicht besser machen. Schließlich ist die Zeit von heute
so rasant, da werde ich im Nu auch schon zum alten Eisen gezählt – und solange ich noch fit im
Code bin, sollte man das nutzen. 😄

---

## 2. Projektstruktur

```
Bildungsprogramm/
├── README.md                   # Diese Datei (übergeordnete Dokumentation)
├── install/                    # Installation-Skripte für alle Plattformen
│   ├── install-linux.sh        # Linux-Installation (Bash)
│   ├── install-macos.sh        # macOS / iOS-Installation (Bash/Zsh)
│   ├── install-windows.cmd     # Windows-Installation (CMD)
│   └── README.md               # Installations-Anleitung
├── Backend/                    # Backend – MariaDB + REST-API + Docker Compose
│   ├── docker-compose.yml      # Docker Compose Konfiguration
│   ├── .env.example            # Umgebungsvariablen Vorlage
│   ├── start-backend.sh        # Automatischer Setup-Script
│   ├── api/                    # REST-API (Node.js / Express)
│   │   ├── src/                # API-Quellcode (Routen, DB, Konfiguration)
│   │   ├── Dockerfile          # API-Container
│   │   └── README.md           # Endpunkt-Referenz
│   ├── init/                   # Docker-Entry-Point SQL
│   ├── migrations/             # Datenbank-Migrationen (in Reihenfolge anwenden)
│   │   ├── 01-schema/          # Kern-Tabellen
│   │   ├── 02-seed/            # Beispieldaten (Kurse, Personen, Events)
│   │   ├── 03-joshua-tree/     # Wissensbaum: Schema + Seed
│   │   ├── 04-youtube/         # YouTube-Videos zum Wissensbaum
│   │   ├── 05-content/         # Beschreibungen + Transkripte
│   │   ├── 06-media/           # Lernclip-URLs (über /api/media)
│   │   ├── 10-grenzen-des-wissens/ # Kanal „Grenzen des Wissens“ (137 Videos)
│   │   └── 11-erklaervideo/    # Scheduler + Tabelle erklaervideo (Erklär-Videos)
│   ├── nginx/                  # Nginx Reverse Proxy / API-Gateway (inkl. /yt/-Player)
│   ├── scripts/                # Hilfs-Skripte (migrate.sh, install-video-tools.sh)
│   ├── data/                   # Docker Volumes
│   └── README.md               # Backend-Anleitung
├── Projekt/                    # Flutter-App-Projekt
│   ├── lib/                    # Quellcode (Dart)
│   │   ├── main.dart           # Einstiegspunkt – runApp()
│   │   ├── app.dart            # MaterialApp, Provider-Setup, Theme
│   │   ├── router/             # go_router-Routen
│   │   ├── config/             # API-Basis-URL
│   │   ├── views/              # UI-Screens (Dashboard, Kurse, Events, Baum, Personen)
│   │   ├── models/             # Datenmodelle & DTOs
│   │   ├── services/           # API-Clients (Dio) pro Domäne
│   │   ├── widgets/            # Wiederverwendbare Komponenten
│   │   └── utils/              # Theme, Formatter, Helfer
│   ├── test/                   # Automatisierte Tests
│   ├── assets/                 # Statische Dateianhänge
│   ├── web/                    # Web-Plattform (flutter create --platforms web)
│   ├── pubspec.yaml            # Abhängigkeiten & Build-Konfiguration
│   ├── analysis_options.yaml   # Lint- & Code-Qualitätsregeln
│   ├── infrastruktur.md        # Detaillierte Infrastruktur-Dokumentation
│   └── README.md               # App-spezifische Kurzdokumentation
└── assets/                     # Root-Level Assets & Bilder
    └── images/                 # Bilder (Community, Hintergrund, etc.)
```

---

## 3. Konzept & Idee

Das **Bildungsprogramm** ist ein Eltern-Kind-Programm, bei dem Eltern gemeinsam mit ihren Kindern
Bildungsinhalte erschaffen. Das Ziel ist es, eine Community aufzubauen, in der Eltern aktiv werden
und gemeinsam ein erlebnisreiches Bildungsprogramm gestalten.

### Kernidee

- **Gemeinsames Erstellen** von Bildungsinhalten durch Eltern und Kinder
- **Community-Bildung** durch gemeinsame Events und Aktivitäten
- **Motivation** durch Anreize wie Grillen, Musik und soziale Events

> „Denn nur zusammen wird aus einem Bildungsprogramm ein Erlebnis, von dem noch die nächste Generation erzählt."

---

## 4. Eltern-Aktivierung

Damit die Eltern bei dem Aufbau helfen und neues erschaffen, setze ich auch für sie ein paar Anreize.
Denn seien wir mal ehrlich: Ein Bildungsprogramm baut sich nicht von allein. Da braucht es Väter,
die am Grill stehen und die Lage unter Kontrolle halten – die einzige Ingenieursleistung, die sie
wirklich beherrschen – und Mütter, die den Salat machen, die Kinder im Blick behalten und dabei
noch das ganze Event organisieren. Klassische Arbeitsteilung: Er drückt die Zange, sie drückt die
Daumen. 😉

### Eltern-Grillevent in der Schule

Der erste Anreiz für die Herren der Schöpfung: **Feuer**. Ganz einfach. Wer eine Wurst professionell
wendet, bekommt hier endlich mal die Anerkennung, die ihm sonst niemand zollt.

![Eltern-Grillevent in der Schule](assets/images/Community.jpg)

### Eltern-Vergnügen – auch ohne Kinder

Und weil auch Eltern mal raus müssen (ja, wirklich), gibt es den zweiten Anreiz: die Eltern-Disko.
Eintritt frei für alle, die mal wieder zeigen wollen, dass sie nicht nur Windeln und
Hausaufgaben können.

![Eltern-Vergnügen – auch ohne Kinder](assets/images/ErwachsenProgrammWennEineWurstsichImGrillverirrt.jpg)

---

## 5. Technische Architektur

### Architektur-Muster

Das Projekt folgt einer **vereinfachten Clean Architecture**:

| Schicht | Pfad | Beschreibung |
|---------|------|-------------|
| **Views** | `Projekt/lib/views/` | UI-Screens und Routes |
| **Models** | `Projekt/lib/models/` | Datenmodelle und DTOs |
| **Services** | `Projekt/lib/services/` | Business Logik und API-Clients |
| **Widgets** | `Projekt/lib/widgets/` | Wiederverwendbare UI-Komponenten |
| **Utils** | `Projekt/lib/utils/` | Extensions, Helper, Formatter |

### Tech Stack

| Bereich | Technologie | Version |
|---------|-------------|---------|
| Framework | [Flutter](https://flutter.dev) | SDK >=3.0.0 |
| State Management | [provider](https://pub.dev/packages/provider) | ^6.1.2 |
| Navigation | [go_router](https://pub.dev/packages/go_router) | ^14.0.0 |
| HTTP Client | [dio](https://pub.dev/packages/dio) | ^5.4.0 |
| i18n | [intl](https://pub.dev/packages/intl) | ^0.19.0 |
| Linting | [flutter_lints](https://pub.dev/packages/flutter_lints) | ^4.0.0 |
| Datenbank | MariaDB (Docker) | 11.4 |
| API | Node.js + Express + mysql2 | Node >= 20 |
| Video-Rendering | HyperFrames + Remotion + ffmpeg | HyperFrames 0.10 |
| Gateway | Nginx (Reverse Proxy) | alpine |

### Konventionen

| Regel | Detail |
|-------|--------|
| Benennung (Variablen) | `camelCase` |
| Benennung (Klassen) | `PascalCase` |
| Dateinamen | `snake_case` |
| Imports | Relative Pfade ab `lib/` |
| Widgets | Stateless bevorzugen, nur bei Notwendigkeit Stateful |

Siehe auch: [infrastruktur.md](Projekt/infrastruktur.md) für vollständige technische Dokumentation.

---

## 6. App-Projekt (`Projekt/`)

Die eigentliche Flutter-App befindet sich im Unterverzeichnis `Projekt/`.

### App-Details

| Feld | Wert |
|------|------|
| **Name** | `bildungsprogramm_app` |
| **Beschreibung** | Flutter-App für das Bildungsprogramm |
| **Version** | `1.0.0+1` |
| **SDK** | Dart `>=3.0.0 <4.0.0` |

### Aktuelle App-Funktionalität

- **Dashboard** (`lib/views/home_view.dart`): Kennzahlen, kommende Termine und Wissensbaum-Einstieg
- **Kurse** (`courses_view.dart`, `course_detail_view.dart`): Suche, Statusfilter, Termine und Materialien
- **Events** (`events_view.dart`): kommende und alle Termine inkl. Auslastung
- **Wissensbaum** (`tree_view.dart`, `tree_detail_view.dart`): Suche über Wissensknoten und Videos, Hierarchie, Videos und Community-Notizen
- **Erklär-Video erstellen** (`erklaervideo_view.dart`): Prompt, gewünschte Videolänge und optional Referenzbilder/-video hochladen. Der Auftrag läuft asynchron über die Tabelle `scheduler` mit Fortschrittsanzeige; ohne Referenzen wird allein aus dem Prompt gerendert. Fertige MP4s liegen unter `Backend/api/media/erklaervideo/` und werden mit Thumbnail und Player angezeigt.
- **Video-Wiedergabe**: Beim Aufklappen eines Videos werden Beschreibung, Lernclip (MP4) und Transkript direkt in der Seite angezeigt. Die Clips erzeugt `Backend/scripts/generate-videos.py` (ffmpeg) und die API liefert sie unter `/api/media/videos/<id>.mp4`.
- **YouTube-Player**: YouTube-Videos laufen als eingebetteter Player direkt in der App. Da webOS die App über `file://` lädt und YouTube das Einbetten solcher Seiten mit Fehler 153 verweigert, wird der Player über die Backend-Seite `/yt/?v=<videoId>` (Nginx, eigener HTTP-Ursprung) geladen. Die Metadaten (Thumbnail, Titel, Kanal, Dauer, Aufrufe, Datum, Beschreibung) werden YouTube-ähnlich dargestellt.
- **YouTube-Import-Sprachen**: Die Kanalliste filtert nach der oben gewählten Import-Sprache (laufende Importe bleiben sichtbar). Die Sprachflagge eines Kanals oder eines einzelnen Videos ist anklickbar und ändert die Import-Sprache; bei Kanälen mit mehreren zugeordneten Beiträgen wird nachgefragt, ob alle zugeordneten Beiträge (inkl. Wissensbaum-Videos) mitgeändert werden sollen (`PATCH /api/youtube-channels/:id` mit `updateVideos`, `PATCH /api/youtube-channels/:id/videos/:videoId`). Löschen ist für Erfasser, Stellvertreter und Administratoren möglich.
- **Kanal „Grenzen des Wissens“**: 137 Videos von Prof. Gerd Ganteför, verteilt auf sieben Themenknoten (Kosmologie & Astrophysik, Physik & Relativität, Klima & Erde, Leben & Evolution, Gesellschaft & Politik, KI/Bewusstsein/Zukunft, Glaube & Philosophie). Migration: `Backend/migrations/10-grenzen-des-wissens/`.
- **Personen** (`persons_view.dart`, `person_detail_view.dart`): Rollenfilter, Familienbeziehungen und Anmeldungen
- **Responsive Shell**: NavigationBar auf Mobilgeräten, NavigationRail ab 900 px
- **API-Anbindung**: typisierte Modelle und Services über Dio, konfigurierbar per `--dart-define=API_BASE_URL=…`
- **Pflegen (Admin)**: Admins sehen in Kurse/Events/Personen einen „Neu“-Button sowie in den Details „Pflegen“ und „Löschen“. Die Formulare öffnen sich direkt mit Eingabefeldern.
- **Kurse buchen (Personen)**: Nicht-Admin-Benutzer können einen Kurs buchen und die Buchung wieder stornieren; „Meine Buchungen“ erscheint im Profil.
- **Tests**: Modell-/Formatter-Tests (`test/models_test.dart`) und Widget-Tests (`test/widget_test.dart`)

Die App erwartet die API standardmäßig unter `http://localhost:8000` (Web/Desktop) bzw.
`http://10.0.2.2:8000` (Android-Emulator).

### Lokalisierung & neue Dialogsprache

Die App unterstützt die Dialogsprachen Deutsch (`de`), Englisch (`en`), Spanisch (`es`),
Polnisch (`pl`) und Französisch (`fr`). Die Texte liegen als ARB-Dateien unter
`Projekt/lib/l10n/app_<code>.arb`; die zentrale Sprachliste im Backend ist
`Backend/api/src/languages.js` (`DIALOG_LANGUAGE_CODES`).

**Wichtig – YouTube-Schnellzuordnung:** Die regelbasierte Schnellzuordnung von
YouTube-Beiträgen (`FACHA_BEGRIFFE` in `Backend/api/src/youtube_import.js`) ist
mehrsprachig aufgebaut. Jedes Fach besitzt Keyword-Listen für **alle** Dialogsprachen
(`keywords: { de: [...], en: [...], es: [...], pl: [...], fr: [...] }`), sodass Titel und
Beschreibungen unabhängig von der Sprache erkannt und demselben Wissensbereich zugeordnet
werden.

**Regel beim Aufnehmen einer neuen Dialogsprache:** Wird eine neue Dialogsprache
aufgenommen, muss sie automatisch mit in die YouTube-Schnellzuordnung aufgenommen werden.
Dazu sind folgende Schritte nötig (der Test `Backend/api/test/youtube.test.js` erzwingt
die Vollständigkeit und schlägt sonst fehl):

1. ARB-Datei `Projekt/lib/l10n/app_<code>.arb` anlegen und in Flutter ergänzen
   (`LocaleProvider`, `ContentLanguageProvider`, `lib/l10n/l10n.dart`).
2. Den Sprachcode in `Backend/api/src/languages.js` (`DIALOG_LANGUAGE_CODES`) aufnehmen.
3. In `Backend/api/src/youtube_import.js` bei **jedem** Eintrag in `FACHA_BEGRIFFE`
   die Keyword-Liste für den neuen Sprachcode unter `keywords.<code>` ergänzen.
4. `Backend/api/test/youtube.test.js` ausführen: Der Test vergleicht die ARB-Sprachen
   automatisch mit `DIALOG_LANGUAGE_CODES` und prüft, dass jedes Fach für jede
   Dialogsprache Keywords besitzt.

### App-README

Siehe auch: [Projekt/README.md](Projekt/README.md)

### Infrastruktur-Dokumentation

Siehe auch: [Projekt/infrastruktur.md](Projekt/infrastruktur.md)

---

## 7. Backend (`Backend/`)

Das Backend besteht aus MariaDB, einer REST-API (Node.js/Express) und Nginx als Gateway –
alles über Docker Compose orchestriert.

### Schnellstart

```bash
cd Backend
chmod +x start-backend.sh
./start-backend.sh
```

> **Port-Konflikt?** Ist `8000` bereits belegt, in `Backend/.env` z. B.
> `API_PORT=8008` setzen und die App mit
> `flutter run --dart-define=API_BASE_URL=http://localhost:8008` starten.

### Verfügbare Dienste

| Dienst | Port | Beschreibung |
|--------|------|-------------|
| **MariaDB** | `localhost:3306` | Hauptdatenbank |
| **API (direkt)** | `localhost:4000` | Express-API ohne Proxy |
| **API (Gateway)** | `localhost:8000` | Nginx → API (`/api/...`) |
| **Worker** | – | Asynchroner Erklär-Video-Renderer (HyperFrames/ffmpeg) |
| **phpMyAdmin** | `localhost:8081` | Web-Datenbankverwaltung |
| **Adminer** | `localhost:9090` | Lightweight DB-Manager |

### Demo-Zugänge (Login)

Die App verlangt eine Anmeldung. Diese Demo-Benutzer werden über
`Backend/migrations/08-auth/seed.sql` angelegt:

| E-Mail | Passwort | Rolle |
|--------|----------|-------|
| `admin@bildungsprogramm.local` | `Admin1234!` | `admin` |
| `test@example.com` | `Test1234!` | `teilnehmer` |

> Die Passwörter sind mit PBKDF2-SHA512 gehasht (identisch zu
> `Backend/api/src/routes/users.js`). Neue Konten lassen sich über den
> „Registrieren“-Button in der App anlegen.

### REST-API

| Methode | Pfad | Beschreibung |
|---------|------|--------------|
| GET | `/api/health` | Health-Check inkl. DB-Status |
| GET | `/api/stats` | Kennzahlen für das Dashboard |
| GET | `/api/courses`, `/api/courses/:id` | Kurse und Kursdetails |
| POST/PATCH/DELETE | `/api/courses…` | Kurse pflegen (nur Admin) |
| GET | `/api/events`, `/api/events/:id` | Veranstaltungen und Details |
| POST/PATCH/DELETE | `/api/events…` | Termine pflegen (nur Admin) |
| GET | `/api/persons`, `/api/persons/:id` | Personen inkl. Familie |
| POST/PATCH/DELETE | `/api/persons…` | Personen pflegen (nur Admin) |
| GET | `/api/bookings` | Eigene Kurs-Buchungen (angemeldet) |
| POST/DELETE | `/api/bookings/:courseId` | Kurs buchen / stornieren (angemeldet) |
| GET/POST/PATCH/DELETE | `/api/registrations…` | Anmeldungen verwalten |
| GET/POST | `/api/feedback` | Feedback lesen/anlegen |
| GET | `/api/tree`, `/api/tree/:id`, `/api/tree/:id/descendants` | Wissensbaum |
| GET | `/api/videos`, `/api/videos/:id` | Videos inkl. Beschreibung/Transkript |
| GET | `/api/media/videos/:id.mp4` | Lernclip als MP4 |
| POST | `/api/erklaervideo` | Erklär-Video-Auftrag anlegen (multipart: `prompt`, `titel`, `dauerSekunden`, optional `images[]`/`video`) |
| GET | `/api/erklaervideo`, `/api/erklaervideo/:id` | Fertige Erklär-Videos |
| GET | `/api/scheduler/:id` | Fortschritt/Status eines asynchronen Auftrags |
| GET | `/api/media/erklaervideo/:datei` | Fertiges Erklär-Video / Thumbnail |
| GET | `/api/materials/:id` | Material inkl. standardisiertem Inhalt |
| GET | `/api/notes`, `/api/mime`, `/api/config` | Zusatzdaten |

Antwortformat: `{ "data": …, "meta": { "total", "limit", "offset" } }`.
Fehler: `{ "error": { "code", "message" } }`.
Vollständige Referenz: [Backend/api/README.md](Backend/api/README.md).

### Migrations-Reihenfolge

`scripts/migrate.sh` wendet automatisch in dieser Reihenfolge an:

1. `00-joshua-tree-rename/schema.sql` (benennt bestehende `jushua_tree` → `joshua_tree` um)
2. `01-schema/schema.sql`
3. `03-joshua-tree/schema.sql`
4. `08-auth/schema.sql`
5. `09-bookings/schema.sql`
6. `11-erklaervideo/schema.sql`
7. `02-seed/seed.sql`
8. `03-joshua-tree/seed.sql`
9. `04-youtube/seed.sql`
10. `05-content/seed.sql`
11. `06-media/seed.sql`
12. `07-geo/seed.sql`
13. `08-auth/seed.sql`

Alle Skripte sind idempotent (`INSERT IGNORE` mit festen UUIDs) und können erneut laufen.

### Datenbank-Schema

| Tabelle | Beschreibung |
|---------|-------------|
| `courses` | Bildungs-Kurse und -Angebote |
| `events` | Veranstaltungen / Termine |
| `persons` | Personen (Eltern, Kinder, Lehrer) |
| `family_relationships` | Eltern-Kind-Beziehungen |
| `registrations` | Anmeldungen zu Events |
| `learning_materials` | Bildungsmaterialien |
| `feedbacks` | Bewertungen und Feedback |
| `activity_log` | Aktivitäts-Protokoll |
| `system_config` | System-Einstellungen |
| `joshua_tree` | Rekursiver Wissens-Baum (Wissenschaft, Technik, Handwerk) |
| `mime_references` | Medien-Typen (Video, PDF, Audio, etc.) |
| `community_notes` | Community-Anmerkungen & Qualitätsprüfung |
| `course_bookings` | Kurs-Buchungen angemeldeter Benutzer |
| `users` | Login-Benutzer inkl. Rolle (admin/teilnehmer) |
| `scheduler` | Asynchrone Aufträge (Erklär-Videos) mit Status/Fortschritt |
| `erklaervideo` | Fertige Erklär-Videos inkl. Dauer, Größe, Thumbnail |

### Erklär-Videos (Rendering-Stack)

Erklär-Videos werden **nicht** über eine KI-Video-API erzeugt, sondern lokal
programmatisch gerendert:

1. Die App lädt Prompt, optionale Videolänge (`dauerSekunden`) und optionales
   Referenzmaterial über `POST /api/erklaervideo` hoch. Ohne Referenzen wird
   allein aus dem Prompt gerendert.
2. Die API legt einen Auftrag in `scheduler` an (`status = queued`).
3. Der Worker (`api/src/worker.js`, eigener Compose-Service `worker`) baut aus
   Prompt und Referenzen eine HTML/GSAP-Komposition (`api/src/composition.js`)
   und rendert sie mit **HyperFrames** deterministisch zu einem MP4.
4. **ffmpeg/ffprobe** erzeugen Thumbnail und Metadaten (Dauer, Auflösung).
5. Das Ergebnis landet in `api/media/erklaervideo/` und in der Tabelle
   `erklaervideo`; die API meldet den Fortschritt über `GET /api/scheduler/:id`.

Benötigte Werkzeuge: **ffmpeg**, **Node.js ≥ 22**, **HyperFrames**, **Remotion**
und **Chrome** (für HyperFrames). Im Docker-Betrieb sind alle im Image
enthalten; lokal richtet `Backend/scripts/install-video-tools.sh` sie ein
(automatisch aufgerufen von `start-backend.sh`, überspringbar mit
`--skip-video-tools`).

```bash
docker compose logs -f worker   # Render-Fortschritt verfolgen
```

### App ↔ API

Die App greift **nicht** direkt auf MariaDB zu, sondern ausschließlich über die REST-API:

```dart
// Standard: http://localhost:8000
// Überschreiben beim Start:
// flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

### Wichtige Befehle

```bash
docker compose up -d --build      # Starte alle Dienste
docker compose down               # Stoppe alle Dienste
docker compose logs -f api        # API-Logs
docker compose logs -f db         # DB-Logs
./scripts/migrate.sh              # Migrationen erneut anwenden
```

Siehe auch: [Backend/README.md](Backend/README.md)

---

## 8. Installation-Skripte (`install/`)

Dieser Ordner enthält plattformübergreifende Installation-Skripte, um das Projekt **from scratch** einzurichten.

### Schnelle Installation

| Plattform | Skript | Befehl |
|-----------|--------|--------|
| **Linux** | `install/install-linux.sh` | `chmod +x install/install-linux.sh && ./install/install-linux.sh` |
| **macOS / iOS** | `install/install-macos.sh` | `chmod +x install/install-macos.sh && ./install/install-macos.sh` |
| **Windows** | `install/install-windows.cmd` | Doppelklick oder `.\install\install-windows.cmd` |

### Was die Skripte tun

1. **Prüfen** verfügbare Tools (Git, Flutter SDK)
2. **Installieren** fehlende Abhängigkeiten
3. **Einrichten** Flutter SDK (falls nicht vorhanden)
4. **Installieren** plattformspezifische Dependencies
5. **Initialisieren** das Projekt (`flutter pub get`)
6. **Starten** die App automatisch (nach Bestätigung)

### Plattform-spezifische Details

- **Linux:** Desktop-Target (GTK3), Android ADB, Chrome
- **macOS/iOS:** Cocoa-Desktop, iOS-Simulator, CocoaPods
- **Windows:** Visual Studio Build Tools, Android ADB

Siehe auch: [install/README.md](install/README.md)

---

## 9. Assets

| Asset | Pfad | Beschreibung |
|-------|------|-------------|
| Hero Image | `assets/images/1BildSagtMehrAls1000Worte.jpg` | Hauptbild / Hero-Bild |
| Community | `assets/images/Community.jpg` | Eltern-Grillevent in der Schule |
| Eltern-Disko | `assets/images/ErwachsenProgrammWennEineWurstsichImGrillverirrt.jpg` | Eltern-Vergnügen ohne Kinder |

Die App enthält ebenfalls ein `assets/` Verzeichnis für zukünftige Bilddateien und Fonts.

---

## 10. Schnellstart

### Voraussetzungen

- [Flutter SDK](https://flutter.dev/docs/get-started/install) >= 3.0.0
- [Docker](https://docs.docker.com/engine/install/) + Docker Compose (für das Backend)
- [Android Studio](https://developer.android.com/studio) oder VS Code
- [Xcode](https://developer.apple.com/xcode/) (macOS, für iOS-Builds)

### Automatische Installation (from scratch)

Das einfachste Setup: Ein Skript, alles automatisch.

```bash
# Linux
chmod +x install/install-linux.sh && ./install/install-linux.sh

# macOS / iOS
chmod +x install/install-macos.sh && ./install/install-macos.sh

# Windows (PowerShell oder CMD)
.\install\install-windows.cmd
```

Siehe auch: [install/README.md](install/README.md) für vollständige Installations-Anleitung.

### Manuelles Setup

```bash
# 1. Backend starten (MariaDB + API + Gateway)
cd Backend
cp .env.example .env
docker compose up -d --build
./scripts/migrate.sh

# 2. App starten
cd ../Projekt
flutter pub get
flutter run                  # Gerät/Emulator
flutter run -d chrome        # Web
flutter build web --release  # Produktions-Build
```

### Tests ausführen

```bash
cd Projekt
flutter test
```

### Code-Qualität prüfen

```bash
cd Projekt
flutter analyze
```

---

## 11. Referenzen

| Dokument | Pfad | Inhalt |
|----------|------|--------|
| App README | [Projekt/README.md](Projekt/README.md) | Kurzdokumentation der Flutter-App |
| Infrastruktur | [Projekt/infrastruktur.md](Projekt/infrastruktur.md) | Vollständige technische Infrastruktur-Dokumentation |
| App Konfiguration | [Projekt/pubspec.yaml](Projekt/pubspec.yaml) | Abhängigkeiten, Assets, Build-Konfiguration |
| Lint-Konfiguration | [Projekt/analysis_options.yaml](Projekt/analysis_options.yaml) | Code-Qualitätsregeln |
| App Einstiegspunkt | [Projekt/lib/main.dart](Projekt/lib/main.dart) | `runApp()` und Locale-Initialisierung |
| App-Shell | [Projekt/lib/app.dart](Projekt/lib/app.dart) | Provider, Router, Theme |
| Router | [Projekt/lib/router/app_router.dart](Projekt/lib/router/app_router.dart) | go_router-Routen |
| Views | [Projekt/lib/views/](Projekt/lib/views/) | Dashboard, Kurse, Events, Wissensbaum, Personen |
| Models | [Projekt/lib/models/models.dart](Projekt/lib/models/models.dart) | Typisierte Datenmodelle |
| Services | [Projekt/lib/services/services.dart](Projekt/lib/services/services.dart) | API-Clients pro Domäne |
| Widgets | [Projekt/lib/widgets/widgets.dart](Projekt/lib/widgets/widgets.dart) | Wiederverwendbare Komponenten |
| Utils | [Projekt/lib/utils/utils.dart](Projekt/lib/utils/utils.dart) | Theme und Formatter |
| API-Referenz | [Backend/api/README.md](Backend/api/README.md) | Alle REST-Endpunkte |
| Migrationen | [Backend/migrations/](Backend/migrations/) | Schema + Seed-Daten |
| Modell-Tests | [Projekt/test/models_test.dart](Projekt/test/models_test.dart) | Parsing und Formatierung |
| Widget-Tests | [Projekt/test/widget_test.dart](Projekt/test/widget_test.dart) | UI-Komponenten |

### Externe Referenzen

| Ressource | Link |
|-----------|------|
| Flutter Docs | https://flutter.dev/docs |
| Dart Language | https://dart.dev/guides |
| Pub Packages | https://pub.dev |
| go_router | https://pub.dev/packages/go_router |
| provider | https://pub.dev/packages/provider |
| dio | https://pub.dev/packages/dio |

---

*Projekt: Bildungsprogramm | Version: 1.0.0+1 | Erstellt: 2026*
