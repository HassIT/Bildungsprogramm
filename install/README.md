# 🎓 Bildungsprogramm – Installation Skripte

Dieser Ordner enthält Installations-Skripte für alle Plattformen, um das Projekt **from scratch** einzurichten.

## Schnellübersicht

| Plattform | Skript | Typ | Beschreibung |
|-----------|--------|-----|-------------|
| **Linux** | [`install-linux.sh`](install-linux.sh) | Bash | Flutter SDK, Desktop-Abhängigkeiten, ADB, Video-Tools |
| **macOS / iOS** | [`install-macos.sh`](install-macos.sh) | Bash / Zsh | Flutter SDK, CocoaPods, iOS-Simulator, Video-Tools |
| **Windows** | [`install-windows.cmd`](install-windows.cmd) | CMD / Batch | Flutter SDK, Visual Studio Build Tools, Video-Tools |

Die Video-Tools (**ffmpeg**, **HyperFrames**, **Remotion**, Chrome) werden für
den Menüpunkt „Erklärvideo“ mitinstalliert. Details:
[`../Backend/scripts/install-video-tools.sh`](../Backend/scripts/install-video-tools.sh).

## Verwendung

### 1. Linux / macOS

```bash
# Skript ausführbar machen
chmod +x install/install-linux.sh    # Linux
chmod +x install/install-macos.sh    # macOS

# Skript ausführen
./install/install-linux.sh
# oder
./install/install-macos.sh
```

Das Skript führt automatisch alle Schritte durch:
1. **Prüft** vorhandene Tools (Git, Flutter)
2. **Installiert** fehlende Abhängigkeiten
3. **Installiert** Flutter SDK (falls nicht vorhanden)
4. **Installiert** plattformspezifische Dependencies
5. **Initialisiert** das Projekt (`flutter pub get`)
6. **Startet** die App automatisch (nach Bestätigung)

### 2. Windows

#### Option A: Doppelklick
Skript direkt ausführen (Doppelklick auf `install-windows.cmd`)

#### Option B: PowerShell (empfohlen)
```powershell
cd .\install\
.\install-windows.cmd
```

Das Skript führt automatisch:
1. **Prüft** Git und Flutter
2. **Installiert** Flutter SDK (via Chocolatey)
3. **Installiert** Visual Studio Build Tools
4. **Initialisiert** das Projekt

## Manuelle Installation (falls Skripte nicht funktionieren)

### Voraussetzungen

| Tool | Link |
|------|------|
| [Flutter SDK](https://flutter.dev/docs/get-started/install) | Download + Installation |
| [Git](https://git-scm.com/downloads) | Versionsverwaltung |
| [Android Studio](https://developer.android.com/studio) | Android-Build |
| [Xcode](https://developer.apple.com/xcode/) (macOS) | iOS-Build |
| [Visual Studio](https://visualstudio.microsoft.com/) (Windows) | Windows-Build |

### Einrichtung

```bash
# 1. Repository klonen
git clone <repo-url>
cd Bildungsprogramm

# 2. In das App-Verzeichnis wechseln
cd Projekt

# 3. Flutter-Abhängigkeiten installieren
flutter pub get

# 4. App starten
flutter run
```

## Troubleshooting

| Problem | Lösung |
|---------|--------|
| `Flutter not found` | PATH prüfen: `export PATH="$HOME/flutter/bin:$PATH"` (Linux/macOS) |
| `No Android SDK` | `flutter doctor --android-licenses` und zustimmen |
| `CocoaPods not found` | `sudo gem install cocoapods` (macOS) |
| `Gradle build failed` | `./gradlew clean` im `android/` Ordner |
| `Xcode build failed` | `pod install` im `ios/` Ordner |

## Skript-Struktur

Jedes Skript enthält folgende Abschnitte:

```
├── 0. Farb-Definitions für lesbare Ausgabe
├── 1. Git prüfen
├── 2. Flutter SDK installieren
├── 3. Plattformspezifische Abhängigkeiten
├── 4. Projekt initialisieren (flutter pub get)
└── 5. App starten
```

## Plattform-spezifische Details

### Linux
- **Desktop-Target:** Linux (GTK3)
- **Android:** ADB + OpenJDK 17
- **Browser:** Chrome

### macOS / iOS
- **Desktop-Target:** macOS (Cocoa)
- **iOS:** Simulator (Xcode) + CocoaPods
- **Browser:** Chrome / Safari

### Windows
- **Desktop-Target:** Windows
- **Android:** ADB
- **Browser:** Chrome

---

*© 2026 Bildungsprogramm | Installation-Skripte*
