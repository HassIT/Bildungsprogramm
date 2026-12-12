#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm App – webOS-Paket (.ipk) bauen
# =============================================================================
# Baut die Flutter-Web-App und verpackt sie mit den webOS-Tools als Web-App
# für LG-Fernseher.
#
# Voraussetzungen:
#   - Flutter im PATH
#   - webOS CLI:  npm install -g @webos-tools/cli
#   - ImageMagick ist NICHT nötig (Icons liegen unter webos/)
#
# Verwendung:
#   cd Projekt
#   ./scripts/build-webos.sh
#
#   API-Basis-URL überschreiben:
#   API_BASE_URL=http://192.168.1.20:8000 ./scripts/build-webos.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

cd "$(dirname "$0")/.."

# Der Fernseher läuft nicht auf dem Entwicklungsrechner, deshalb muss die API
# über die LAN-Adresse erreichbar sein (nicht localhost).
API_BASE_URL="${API_BASE_URL:-http://10.10.10.20:8000}"

APP_DIR="build/webos/app"
DIST_DIR="dist"

command -v flutter >/dev/null 2>&1 || {
    echo -e "${RED}[FEHLER]${NC} flutter ist nicht im PATH."
    exit 1
}
command -v ares-package >/dev/null 2>&1 || {
    echo -e "${RED}[FEHLER]${NC} webOS CLI fehlt: npm install -g @webos-tools/cli"
    exit 1
}

echo -e "${YELLOW}[WEBOS]${NC} API-Basis-URL: ${API_BASE_URL}"

# 1. Web-Build (Canvaskit lokal, damit der Fernseher nicht ans CDN muss)
echo -e "${YELLOW}[WEBOS]${NC} Baue Flutter-Web-App ..."
flutter pub get >/dev/null
flutter build web --release \
    --base-href / \
    --no-web-resources-cdn \
    --dart-define="API_BASE_URL=${API_BASE_URL}" >/dev/null

# 2. Paketverzeichnis zusammenstellen
echo -e "${YELLOW}[WEBOS]${NC} Stelle Paket zusammen ..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR"
cp -r build/web/. "$APP_DIR/"

# webOS lädt die App aus einem lokalen Verzeichnis -> relative Basis-URL.
sed -i 's|<base href="/">|<base href="./">|' "$APP_DIR/index.html"

# webOS lädt Web-Apps über file://. Eine Service-Worker-Registrierung bringt
# dort den WAM-Renderer zum Absturz (App startet, beendet sich sofort wieder).
# Deshalb die serviceWorkerSettings aus dem generierten Bootstrap entfernen.
python3 - "$APP_DIR/flutter_bootstrap.js" <<'PY'
import re, sys
path = sys.argv[1]
src = open(path).read()
patched = re.sub(r'serviceWorkerSettings\s*:\s*\{[^{}]*\}\s*,?', '', src)
if patched == src:
    sys.exit('serviceWorkerSettings nicht gefunden')
open(path, 'w').write(patched)
PY
rm -f "$APP_DIR/flutter_service_worker.js"
if grep -A5 "_flutter.loader.load({" "$APP_DIR/flutter_bootstrap.js" | grep -q "serviceWorkerSettings"; then
    echo -e "${RED}[FEHLER]${NC} Service-Worker-Patch fehlgeschlagen."
    exit 1
fi

cp webos/appinfo.json "$APP_DIR/appinfo.json"
cp webos/icon.png "$APP_DIR/icon.png"
cp webos/largeIcon.png "$APP_DIR/largeIcon.png"

# 3. IPK erzeugen
echo -e "${YELLOW}[WEBOS]${NC} Erzeuge .ipk ..."
rm -rf "$DIST_DIR"
ares-package "$APP_DIR" -o "$DIST_DIR" >/dev/null

IPK=$(find "$DIST_DIR" -maxdepth 1 -name '*.ipk' -print -quit)
if [ -z "$IPK" ]; then
    echo -e "${RED}[FEHLER]${NC} Kein .ipk erzeugt."
    exit 1
fi

echo -e "${GREEN}[OK]${NC} Fertig: ${IPK}"
echo
echo "Installation auf dem Fernseher (Entwicklermodus aktiv, Gerät eingerichtet):"
echo "  ares-setup-device            # einmalig: TV als Gerät anlegen"
echo "  ares-install -d tv ${IPK}"
echo "  ares-launch  -d tv com.bildungsprogramm.app"
