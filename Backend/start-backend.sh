#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Backend Start Skript
# =============================================================================
# Startet das komplette Backend: MariaDB, phpMyAdmin, Adminer, Nginx
# und initialisiert die Datenbank.
#
# Verwendung:
#   chmod +x start-backend.sh
#   ./start-backend.sh
# =============================================================================

set -euo pipefail

# --- Farben ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()   { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()    { echo -e "${RED}[FEHLER]${NC} $1" >&2; }

# --- Skript-Verzeichnis ermitteln ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(dirname "$SCRIPT_DIR")"

echo "============================================================"
echo "  🎓 Bildungsprogramm – Backend Setup"
echo "============================================================"
echo ""

# =============================================================================
# Schritt 1: Verzeichnis-Struktur prüfen und erstellen
# =============================================================================
log "Prüfe Verzeichnis-Struktur..."

mkdir -p "$BACKEND_DIR"/{data/mysql,data/mariadb,migrations/01-schema,migrations/02-seed,init,nginx,scripts}
log "Verzeichnis-Struktur bereit."

# =============================================================================
# Schritt 2: .env Datei erstellen (falls nicht vorhanden)
# =============================================================================
ENV_FILE="$BACKEND_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
    log "Erstelle .env Datei..."
    cp "$BACKEND_DIR/.env.example" "$ENV_FILE" 2>/dev/null || (
        # Inline .env erstellen
        cat > "$ENV_FILE" << 'ENVEOF'
DB_ROOT_PASSWORD=bildungsprogramm_root
DB_NAME=bildungsprogramm
DB_USER=bp_user
DB_PASSWORD=bp_secret_2026
DB_PORT=3306
PMA_PORT=8081
ADMINER_PORT=9090
API_PORT=8000
ENVEOF
    )
    log ".env Datei erstellt."
else
    log ".env Datei existiert bereits."
fi

# .env laden
if [ -f "$ENV_FILE" ]; then
    export $(grep -v '^#' "$ENV_FILE" | xargs)
fi

# =============================================================================
# Schritt 3: Docker Compose hochfahren
# =============================================================================
log "Starte Docker Compose..."

cd "$BACKEND_DIR"

if command -v docker &>/dev/null && docker compose version &>/dev/null; then
    docker compose up -d --remove-orphans
    log "Docker Compose Dienste gestartet."
else
    err "Docker Compose wurde nicht gefunden."
    exit 1
fi

echo ""

# =============================================================================
# Schritt 4: Warten bis MariaDB bereit ist
# =============================================================================
log "Warte auf MariaDB..."

for i in $(seq 1 60); do
    if docker exec bdp_mariadb mariadb-admin ping &>/dev/null; then
        log "MariaDB ist bereit! ($i Sekunden)"
        break
    fi
    if [ "$i" -eq 60 ]; then
        err "MariaDB wurde nach 60 Sekunden nicht bereit."
        exit 1
    fi
    sleep 1
done

# =============================================================================
# Schritt 5: Datenbank initialisieren
# =============================================================================
log "Initialisiere Datenbank..."

# Schema anwenden
log "  Wende Schema an..."
docker exec -i bdp_mariadb mariadb -u root -p"$DB_ROOT_PASSWORD" "$DB_NAME" < "$BACKEND_DIR/migrations/01-schema/schema.sql" || (
    # Falls Tabellen existieren, ignoriere Fehler
    true
)
log "  Schema angewendet."

# Seed-Daten anwenden
log "  Wende Seed-Daten an..."
docker exec -i bdp_mariadb mariadb -u root -p"$DB_ROOT_PASSWORD" "$DB_NAME" < "$BACKEND_DIR/migrations/02-seed/seed.sql" || true
log "  Seed-Daten angewendet."

echo ""

# =============================================================================
# Schritt 6: Status anzeigen
# =============================================================================
echo "============================================================"
echo "  ✅ Backend erfolgreich eingerichtet!"
echo "============================================================"
echo ""
echo "Verfügbare Dienste:"
echo "  ┌──────────────────────────────────────────────────────────────┐"
echo "  │ MariaDB     │ localhost:3306     │ Hauptdatenbank            │"
echo "  │ phpMyAdmin  │ localhost:8081     │ Web-Datenbankverwaltung   │"
echo "  │ Adminer     │ localhost:9090     │ Lightweight DB-Manager    │"
echo "  │ API Proxy   │ localhost:8000     │ Nginx Reverse Proxy       │"
echo "  └──────────────────────────────────────────────────────────────┘"
echo ""
echo "Verbindungsdaten:"
echo "  Host:      localhost"
echo "  Port:      $DB_PORT"
echo "  Datenbank: $DB_NAME"
echo "  Benutzer:  $DB_USER"
echo "  Passwort:  $DB_PASSWORD"
echo "  Root:      $DB_ROOT_PASSWORD"
echo ""
echo "Häufige Befehle:"
echo "  docker compose up -d              → Starte Dienste"
echo "  docker compose down               → Stoppe Dienste"
echo "  docker compose logs -f db         → DB-Logs"
echo "  docker compose restart            → Neustart"
echo "  docker compose ps                 → Status prüfen"
echo "  docker exec -it bdp_mariadb bash  → In Container"
echo ""
echo "============================================================"

# Automatisch phpMyAdmin im Browser öffnen
read -p "phpMyAdmin im Browser öffnen? (j/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xdg-open "http://localhost:8081" 2>/dev/null || true
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        open "http://localhost:8081" 2>/dev/null || true
    fi
fi
