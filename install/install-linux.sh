#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Linux Install Skript
# =============================================================================
# Installiert alle Abhängigkeiten für die Flutter-Build-Umgebung unter Linux.
# Startet die App nach erfolgreicher Installation.
#
# Verwendung:
#   chmod +x install-linux.sh
#   ./install-linux.sh
#
# Erfordert: curl, git (sollten auf den meisten Linux-Distros vorhanden sein)
# =============================================================================

set -euo pipefail

# --- Farb-Definitions für lesbare Ausgabe ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[FEHLER]${NC} $1" >&2; }

# --- Verzeichnis des Skripts ermitteln ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(realpath "$SCRIPT_DIR/..")"
APP_DIR="$PROJECT_ROOT/Projekt"

echo "============================================================"
echo "  🎓 Bildungsprogramm – Linux Installation"
echo "============================================================"
echo ""

# =============================================================================
# Schritt 1: Git prüfen
# =============================================================================
log "Prüfe Git..."
if ! command -v git &> /dev/null; then
    warn "Git nicht gefunden. Installiere Git..."
    if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y git
    elif command -v pacman &> /dev/null; then
        sudo pacman -S git
    elif command -v dnf &> /dev/null; then
        sudo dnf install git
    elif command -v zypper &> /dev/null; then
        sudo zypper install git
    else
        err "Bitte installiere Git manuell: https://git-scm.com/downloads"
        exit 1
    fi
else
    log "Git ist installiert: $(git --version)"
fi

# =============================================================================
# Schritt 2: Flutter SDK installieren (falls nicht vorhanden)
# =============================================================================
log "Prüfe Flutter SDK..."

if command -v flutter &> /dev/null; then
    FLUTTER_VERSION=$(flutter --version 2>/dev/null | head -1)
    log "Flutter ist bereits installiert: $FLUTTER_VERSION"
else
    log "Installiere Flutter SDK..."
    FLUTTER_DIR="$HOME/flutter"

    if [ ! -d "$FLUTTER_DIR" ]; then
        # Flutter SDK herunterladen
        log "Lade Flutter SDK herunter..."
        mkdir -p "$HOME"
        cd "$HOME"
        git clone https://github.com/flutter/flutter.git -b stable --depth 1
        log "Flutter SDK geklont nach: $FLUTTER_DIR"
    else
        log "Flutter SDK existiert bereits: $FLUTTER_DIR"
    fi

    # PATH hinzufügen
    echo ""
    echo "# Flutter SDK" >> "$HOME/.bashrc"
    echo "export PATH=\"\$HOME/flutter/bin:\$HOME/flutter/bin/cache/dart-sdk/bin:\$PATH\"" >> "$HOME/.bashrc"
    export PATH="$HOME/flutter/bin:$HOME/flutter/bin/cache/dart-sdk/bin:$PATH"
    log "Flutter zu PATH hinzugefügt"

    # Flutter Doctor ausführen (nicht-interaktiv, Warnungen ignorieren)
    log "Führe 'flutter doctor' aus..."
    flutter doctor --verbose 2>/dev/null || true
fi

echo ""

# =============================================================================
# Schritt 3: Linux-spezifische Abhängigkeiten
# =============================================================================
log "Installiere Linux-spezifische Abhängigkeiten..."

# Desktop-Entwicklung (Linux/Chrome)
if command -v apt-get &> /dev/null; then
    sudo apt-get update
    sudo apt-get install -y \
        clang \
        cmake \
        ninja-build \
        libgtk-3-dev \
        liblzma-dev \
        libstdc++-12-dev \
        libcurl4-openssl-dev \
        wget \
        zip \
        unzip \
        openjdk-17-jdk \
        python3 \
        build-essential \
        libssl-dev \
        pkg-config \
        libunwind-dev \
        libxml2 \
        libxml2-dev \
        libxkbcommon0 \
        fonts-liberation \
        fonts-noto-color-emoji
fi
log "Linux-Abhängigkeiten installiert"

echo ""

# =============================================================================
# Schritt 4: Android SDK / CLI Tools (optional)
# =============================================================================
log "Installiere Android SDK-Tools..."

if ! command -v adb &> /dev/null; then
    if command -v apt-get &> /dev/null; then
        sudo apt-get install -y android-tools-adb
        log "Android ADB installiert"
    else
        warn "ADB nicht automatisch installiert. Bitte manuell installieren."
    fi
else
    log "ADB ist bereits installiert: $(adb version 2>&1 | head -1)"
fi

# Java prüfen
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -1)
    log "Java ist installiert: $JAVA_VERSION"
else
    warn "Java nicht gefunden. Bitte Java 17+ installieren."
fi

echo ""

# =============================================================================
# Schritt 4b: Video-Tools für Erklär-Videos (ffmpeg, HyperFrames, Remotion)
# =============================================================================
log "Richte Video-Tools ein (ffmpeg, HyperFrames, Remotion) ..."

# ffmpeg
if command -v ffmpeg &> /dev/null && command -v ffprobe &> /dev/null; then
    log "ffmpeg ist bereits installiert."
elif command -v apt-get &> /dev/null; then
    sudo apt-get install -y ffmpeg
fi

# Node.js >= 22 (HyperFrames benötigt Node >= 22.19)
NODE_OK=0
if command -v node &> /dev/null; then
    NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
    [ "$NODE_MAJOR" -ge 22 ] && NODE_OK=1
fi
if [ "$NODE_OK" -ne 1 ]; then
    log "Installiere Node.js 22 (für HyperFrames) ..."
    if command -v apt-get &> /dev/null; then
        curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
        sudo apt-get install -y nodejs
    else
        warn "Bitte Node.js >= 22 manuell installieren: https://nodejs.org"
    fi
fi

# HyperFrames + Remotion + Chrome (gemeinsames Skript des Backends)
if [ -x "$PROJECT_ROOT/Backend/scripts/install-video-tools.sh" ]; then
    "$PROJECT_ROOT/Backend/scripts/install-video-tools.sh" \
        || warn "Video-Tools konnten nicht vollständig eingerichtet werden."
else
    warn "Backend/scripts/install-video-tools.sh nicht gefunden."
fi

echo ""

# =============================================================================
# Schritt 5: Flutter-Projekt initialisieren
# =============================================================================
log "Wechsle in das App-Verzeichnis: $APP_DIR"
cd "$APP_DIR"

# Abhängigkeiten installieren
log "Installiere Dart/Flutter-Abhängigkeiten..."
flutter pub get

echo ""

# =============================================================================
# Schritt 6: Gerät-Prüfung
# =============================================================================
log "Prüfe verfügbare Geräte..."
flutter devices 2>/dev/null || true

echo ""

# =============================================================================
# Schritt 7: App starten
# =============================================================================
log "Starte die App..."
echo ""
echo "============================================================"
echo "  🎉 Installation abgeschlossen!"
echo "============================================================"
echo ""
echo "Die App ist nun bereit."
echo ""
echo "Verfügbare Befehle:"
echo "  flutter run                  → App auf erstbestes Gerät starten"
echo "  flutter run -d chrome        → Im Browser starten"
echo "  flutter run -d linux         → Desktop-App starten"
echo "  flutter run -d <device>      → Auf spezifischem Gerät starten"
echo "  flutter test                 → Tests ausführen"
echo "  flutter analyze              → Code-Qualität prüfen"
echo ""
echo "============================================================"

# App automatisch starten
read -p "App jetzt starten? (j/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    flutter run
fi
