#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – macOS / iOS Install Skript
# =============================================================================
# Installiert alle Abhängigkeiten für die Flutter-Build-Umgebung unter macOS.
# Startet die App nach erfolgreicher Installation.
#
# Verwendung:
#   chmod +x install-macos.sh
#   ./install-macos.sh
#
# Erfordert:
#   - macOS 10.15+ (Catalina oder neuer)
#   - Xcode Command Line Tools
#   - Apple Developer Account (für App-Signing)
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
echo "  🎓 Bildungsprogramm – macOS / iOS Installation"
echo "============================================================"
echo ""

# =============================================================================
# Schritt 0: macOS-Version prüfen
# =============================================================================
log "Prüfe macOS-Version..."

if [[ "$(uname)" != "Darwin" ]]; then
    err "Dieses Skript läuft nur auf macOS."
    exit 1
fi

OS_VERSION=$(sw_vers -productVersion 2>/dev/null || echo "unbekannt")
log "macOS Version: $OS_VERSION"

if [[ "${OS_VERSION%%.*}" -lt 10 ]]; then
    err "macOS 10.15 (Catalina) oder neuer erforderlich."
    exit 1
fi

echo ""

# =============================================================================
# Schritt 1: Xcode Command Line Tools installieren
# =============================================================================
log "Prüfe Xcode Command Line Tools..."

if ! xcode-select -p &>/dev/null; then
    warn "Xcode Command Line Tools nicht gefunden. Installiere..."
    xcode-select --install || (
        err "Xcode Command Line Tools Installation fehlgeschlagen."
        exit 1
    )
    log "Xcode Command Line Tools installiert"
else
    log "Xcode Command Line Tools sind installiert"
fi

# =============================================================================
# Schritt 2: Homebrew installieren (falls nicht vorhanden)
# =============================================================================
log "Prüfe Homebrew..."

if ! command -v brew &> /dev/null; then
    warn "Homebrew nicht gefunden. Installiere Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    log "Homebrew installiert"
else
    log "Homebrew ist installiert: $(brew --version | head -1)"
fi

# Homebrew aktualisieren
brew update
brew upgrade && brew cleanup

echo ""

# =============================================================================
# Schritt 3: Homebrew-Pakete installieren
# =============================================================================
log "Installiere Homebrew-Pakete..."

brew install \
    git \
    curl \
    wget \
    libxml2 \
    libxslt \
    icu4c \
    openssl@3 \
    coreutils \
    xquartz \
    ffmpeg \
    node

log "Homebrew-Pakete installiert"

echo ""

# =============================================================================
# Schritt 3b: Video-Tools für Erklär-Videos (ffmpeg, HyperFrames, Remotion)
# =============================================================================
log "Richte Video-Tools ein (ffmpeg, HyperFrames, Remotion) ..."

if command -v node &> /dev/null && [ "$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)" -ge 22 ]; then
    log "Node.js $(node -v) gefunden."
else
    warn "Node.js >= 22 fehlt. Bitte 'brew install node' ausführen."
fi

if [ -x "$PROJECT_ROOT/Backend/scripts/install-video-tools.sh" ]; then
    "$PROJECT_ROOT/Backend/scripts/install-video-tools.sh" \
        || warn "Video-Tools konnten nicht vollständig eingerichtet werden."
else
    warn "Backend/scripts/install-video-tools.sh nicht gefunden."
fi

echo ""

# =============================================================================
# Schritt 4: Flutter SDK installieren (falls nicht vorhanden)
# =============================================================================
log "Prüfe Flutter SDK..."

if command -v flutter &> /dev/null; then
    FLUTTER_VERSION=$(flutter --version 2>/dev/null | head -1)
    log "Flutter ist bereits installiert: $FLUTTER_VERSION"
else
    log "Installiere Flutter SDK..."
    FLUTTER_DIR="$HOME/flutter"

    if [ ! -d "$FLUTTER_DIR" ]; then
        # Flutter SDK herunterladen und installieren
        log "Lade Flutter SDK herunter..."
        curl -L -o "$HOME/Downloads/flutter_sdk.zip" https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_stable.zip 2>/dev/null || (
            warn "curl Download fehlgeschlagen. Manueller Download:"
            warn "https://flutter.dev/docs/get-started/install/macos"
            exit 1
        )

        mkdir -p "$FLUTTER_DIR"
        unzip -q "$HOME/Downloads/flutter_sdk.zip" -d "$FLUTTER_DIR/.." 2>/dev/null || (
            warn "Manuelles Entpacken..."
            ditto -x -k "$HOME/Downloads/flutter_sdk.zip" "$FLUTTER_DIR/.."
        )
        rm -f "$HOME/Downloads/flutter_sdk.zip"

        log "Flutter SDK installiert nach: $FLUTTER_DIR"
    else
        log "Flutter SDK existiert bereits: $FLUTTER_DIR"
    fi

    # PATH hinzufügen
    cat >> "$HOME/.zshrc" << 'FLUTTER_PATH'

# Flutter SDK
export PATH="$HOME/flutter/bin:$HOME/flutter/bin/cache/dart-sdk/bin:$PATH"
FLUTTER_PATH

    export PATH="$HOME/flutter/bin:$HOME/flutter/bin/cache/dart-sdk/bin:$PATH"
    log "Flutter zu PATH hinzugefügt"

    # Flutter Doctor ausführen
    log "Führe 'flutter doctor' aus..."
    flutter doctor --verbose 2>/dev/null || true
fi

echo ""

# =============================================================================
# Schritt 5: CocoaPods für iOS-Abhängigkeiten installieren
# =============================================================================
log "Installiere CocoaPods..."

if ! command -v pod &> /dev/null; then
    sudo gem install cocoapods || (
        warn "CocoaPods über gem fehlgeschlagen. Versuche über Homebrew..."
        brew install cocoapods || warn "CocoaPods Installation fehlgeschlagen"
    )
else
    log "CocoaPods ist installiert: $(pod --version)"
fi

echo ""

# =============================================================================
# Schritt 6: iOS-Simulator prüfen
# =============================================================================
log "Prüfe iOS-Simulator..."

SIM_COUNT=$(xcrun simctl list devices -j 2>/dev/null | python3 -c "import sys,json; data=json.load(sys.stdin); print(len(data.get('devices', {}).get('iOS', {}).get('com.apple.CoreSimulator.SimRuntime.iOS', [{}])[0].get('isAvailable', 0)))" 2>/dev/null || echo "0")

if [ "$SIM_COUNT" -eq 0 ] 2>/dev/null; then
    warn "Keine iOS-Simulatoren gefunden. Installiere einen..."
    # Xcode kann manuell über Xcode > Preferences > Platforms öffnen
    warn "iOS-Simulator: Xcode > Preferences > Platforms hinzufügen"
else
    log "iOS-Simulatoren gefunden ($SIM_COUNT)"
fi

echo ""

# =============================================================================
# Schritt 7: Projekt initialisieren
# =============================================================================
log "Wechsle in das App-Verzeichnis: $APP_DIR"
cd "$APP_DIR" || exit 1

# Abhängigkeiten installieren
log "Installiere Dart/Flutter-Abhängigkeiten..."
flutter pub get

# iOS-spezifische Abhängigkeiten
log "Installiere iOS-CocoaPods-Abhängigkeiten..."
cd ios && pod install && cd .. || warn "CocoaPods konnte nicht initialisiert werden"

echo ""

# =============================================================================
# Schritt 8: App starten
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
echo "  flutter run                     → App auf erstbestes Gerät starten"
echo "  flutter run -d iphone           → Auf iPhone Simulator starten"
echo "  flutter run -d chrome           → Im Browser starten"
echo "  flutter run -d macos            → macOS Desktop-App starten"
echo "  flutter test                    → Tests ausführen"
echo "  flutter analyze                 → Code-Qualität prüfen"
echo ""
echo "============================================================"

# App automatisch starten
read -p "App jetzt starten? (j/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    flutter run
fi
