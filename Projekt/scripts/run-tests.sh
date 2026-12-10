#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm App – Alle Tests ausführen
# =============================================================================
# Führtflutter analyze, Unit-Tests für Modelle und Widget-Tests aus.
#
# Verwendung:
#   cd Projekt
#   chmod +x scripts/run-tests.sh   # einmalig
#   ./scripts/run-tests.sh           # Tests ausführen
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

cd "$(dirname "$0")/.."

echo -e "${GREEN}[TEST]${NC} Starte alle Tests...\n"

FAILED=0

# 1. Abhängigkeiten sicherstellen
echo -e "${YELLOW}[TEST]${NC} Installiere Abhängigkeiten..."
flutter pub get --no-prebuild --no-example >/dev/null 2>&1 || true

# 2. Static Analysis
echo -e "${YELLOW}[TEST]${NC} Analyse..."
if ! flutter analyze --no-pub 2>&1; then
    echo -e "${RED}[FEHLER]${NC} flutter analyze fehlgeschlagen"
    FAILED=1
else
    echo -e "${GREEN}[OK]${NC} Keine Analysen-Fehler\n"
fi

# 3. Unit-Tests (Modelle + Services)
echo -e "${YELLOW}[TEST]${NC} Unit-Tests..."
if ! flutter test --no-pub 2>&1; then
    echo -e "${RED}[FEHLER]${NC} flutter test fehlgeschlagen"
    FAILED=1
else
    echo -e "${GREEN}[OK]${NC} Alle Unit-Tests bestanden\n"
fi

# Ergebnis
if [ "$FAILED" -eq 1 ]; then
    echo -e "${RED}[FEHLER]${NC} Ein oder mehrere Tests sind fehlgeschlagen."
    exit 1
else
    echo -e "${GREEN}[ERFOLG]${NC} Alle Tests bestanden!"
    exit 0
fi
