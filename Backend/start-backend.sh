#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Backend starten
# =============================================================================
# Startet MariaDB, die REST-API, phpMyAdmin, Adminer und Nginx und wendet
# anschließend alle Migrationen an.
#
# Verwendung:
#   ./start-backend.sh                     # starten + Migrationen
#   ./start-backend.sh --no-open           # ohne Browser zu öffnen
#   ./start-backend.sh --skip-video-tools  # Video-Tools lokal nicht prüfen
#
# Die Erklär-Video-Tools (ffmpeg, HyperFrames, Remotion) stecken im
# Docker-Image. Zusätzlich werden sie – falls nötig – lokal für die
# Entwicklung eingerichtet (scripts/install-video-tools.sh).
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[FEHLER]${NC} $1" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

OPEN_BROWSER=1
VIDEO_TOOLS=1
for arg in "$@"; do
    case "$arg" in
        --no-open) OPEN_BROWSER=0 ;;
        --skip-video-tools) VIDEO_TOOLS=0 ;;
        *) warn "Unbekannte Option ignoriert: $arg" ;;
    esac
done

echo "============================================================"
echo "  🎓 Bildungsprogramm – Backend Setup"
echo "============================================================"
echo ""

# -----------------------------------------------------------------------------
# 1. Docker prüfen
# -----------------------------------------------------------------------------
if ! command -v docker >/dev/null 2>&1; then
    err "Docker wurde nicht gefunden. Bitte Docker installieren."
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    err "Docker Compose (Plugin) wurde nicht gefunden."
    exit 1
fi

# -----------------------------------------------------------------------------
# 2. .env anlegen
# -----------------------------------------------------------------------------
if [ ! -f .env ]; then
    log "Erstelle .env aus .env.example ..."
    cp .env.example .env
fi

set -a
# shellcheck disable=SC1091
. ./.env
set +a

# -----------------------------------------------------------------------------
# 3. Dienste starten
# -----------------------------------------------------------------------------
log "Starte Docker Compose (MariaDB, API, Tools, Nginx) ..."
docker compose up -d --build --remove-orphans

# -----------------------------------------------------------------------------
# 4. Auf MariaDB warten
# -----------------------------------------------------------------------------
log "Warte auf MariaDB ..."
for i in $(seq 1 60); do
    if docker exec bdp_mariadb mariadb-admin ping --silent >/dev/null 2>&1; then
        log "MariaDB ist bereit (${i}s)."
        break
    fi
    if [ "$i" -eq 60 ]; then
        err "MariaDB wurde nach 60 Sekunden nicht bereit."
        docker compose logs --tail=50 db >&2 || true
        exit 1
    fi
    sleep 1
done

# -----------------------------------------------------------------------------
# 5. Schema + Seed-Daten anwenden
# -----------------------------------------------------------------------------
log "Wende Datenbank-Migrationen an ..."
"$SCRIPT_DIR/scripts/migrate.sh"

# -----------------------------------------------------------------------------
# 5a. Erklär-Video-Tools (ffmpeg, HyperFrames, Remotion, Chrome)
# -----------------------------------------------------------------------------
# Im Docker-Betrieb sind diese Werkzeuge bereits im Image enthalten. Für die
# lokale Entwicklung (Worker direkt auf dem Host) richten wir sie zusätzlich
# einmalig ein.
if [ "$VIDEO_TOOLS" -eq 1 ]; then
    if command -v ffmpeg >/dev/null 2>&1 && command -v node >/dev/null 2>&1; then
        log "Prüfe Video-Tools (ffmpeg, HyperFrames, Remotion) ..."
        "$SCRIPT_DIR/scripts/install-video-tools.sh" \
            || warn "Video-Tools konnten nicht vollständig eingerichtet werden. Erklär-Videos laufen weiterhin über den Docker-Worker."
    else
        warn "ffmpeg/Node lokal nicht gefunden – Video-Tools werden nicht lokal eingerichtet (Docker-Worker enthält sie)."
    fi
fi

# -----------------------------------------------------------------------------
# 5b. Lernclips erzeugen (nur wenn noch keine vorhanden sind)
# -----------------------------------------------------------------------------
if command -v ffmpeg >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
    if ! compgen -G "$SCRIPT_DIR/api/media/videos/*.mp4" >/dev/null; then
        log "Erzeuge Lernclips für die Videos (einmalig) ..."
        python3 "$SCRIPT_DIR/scripts/generate-videos.py" || warn "Lernclips konnten nicht erzeugt werden."
    fi
else
    warn "ffmpeg nicht gefunden – Lernclips werden nicht erzeugt."
fi

# -----------------------------------------------------------------------------
# 6. Auf API warten
# -----------------------------------------------------------------------------
log "Warte auf API ..."
for i in $(seq 1 60); do
    if curl -fsS "http://localhost:${API_SERVICE_PORT:-4000}/api/health" >/dev/null 2>&1; then
        log "API ist bereit (${i}s)."
        break
    fi
    if [ "$i" -eq 60 ]; then
        warn "API ist noch nicht erreichbar. Logs:"
        docker compose logs --tail=50 api >&2 || true
        break
    fi
    sleep 1
done

# -----------------------------------------------------------------------------
# 7. Zusammenfassung
# -----------------------------------------------------------------------------
echo ""
echo "============================================================"
echo "  ✅ Backend erfolgreich gestartet!"
echo "============================================================"
echo ""
echo "Dienste:"
echo "  API (Gateway)  http://localhost:${API_PORT:-8000}/api/health"
echo "  API (direkt)   http://localhost:${API_SERVICE_PORT:-4000}/api/health"
echo "  phpMyAdmin     http://localhost:${PMA_PORT:-8081}"
echo "  Adminer        http://localhost:${ADMINER_PORT:-9090}"
echo "  MariaDB        localhost:${DB_PORT:-3306}"
echo ""
echo "Verbindungsdaten:"
echo "  Datenbank: ${DB_NAME:-bildungsprogramm}"
echo "  Benutzer:  ${DB_USER:-bp_user}"
echo "  Passwort:  ${DB_PASSWORD:-bp_secret_2026}"
echo ""
echo "Nützliche Befehle:"
echo "  docker compose logs -f api        → API-Logs"
echo "  docker compose logs -f worker     → Erklär-Video-Worker (Render-Fortschritt)"
echo "  docker compose logs -f db         → DB-Logs"
echo "  ./scripts/migrate.sh              → Migrationen erneut anwenden"
echo "  docker compose down               → Dienste stoppen"
echo ""

if [ "$OPEN_BROWSER" -eq 1 ] && [ -t 0 ]; then
    read -r -p "phpMyAdmin im Browser öffnen? (j/n): " -n 1 REPLY || true
    echo ""
    if [[ "${REPLY:-}" =~ ^[Yy]$ ]]; then
        URL="http://localhost:${PMA_PORT:-8081}"
        if [[ "$OSTYPE" == "linux-gnu"* ]]; then
            xdg-open "$URL" >/dev/null 2>&1 || true
        elif [[ "$OSTYPE" == "darwin"* ]]; then
            open "$URL" >/dev/null 2>&1 || true
        fi
    fi
fi
