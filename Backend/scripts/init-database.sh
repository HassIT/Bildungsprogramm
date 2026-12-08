#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Datenbank Initialisierung
# =============================================================================
# Initialisiert die MariaDB-Datenbank mit Schema und Seed-Daten.
# Kann sowohl im Docker-Container als auch lokal ausgeführt werden.
#
# Verwendung:
#   chmod +x scripts/init-database.sh
#   ./scripts/init-database.sh
#
# Umgebungsvariablen:
#   DB_HOST       = Datenbank-Host (Default: localhost)
#   DB_PORT       = Datenbank-Port (Default: 3306)
#   DB_NAME       = Datenbankname (Default: bildungsprogramm)
#   DB_USER       = Datenbankbenutzer (Default: bp_user)
#   DB_PASSWORD   = Passwort (Default: bp_secret_2026)
#   DB_ROOT_PASS  = Root-Passwort (Default: bildungsprogramm_root)
# =============================================================================

set -euo pipefail

# --- Default Werte ---
DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-bildungsprogramm}"
DB_USER="${DB_USER:-bp_user}"
DB_PASSWORD="${DB_PASSWORD:-bp_secret_2026}"
DB_ROOT_PASS="${DB_ROOT_PASS:-bildungsprogramm_root}"

# Skript-Verzeichnis ermitteln
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
SCHEMA_FILE="$BASE_DIR/migrations/01-schema/schema.sql"
SEED_FILE="$BASE_DIR/migrations/02-seed/seed.sql"

# --- Farben ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()   { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()    { echo -e "${RED}[FEHLER]${NC} $1" >&2; }

# =============================================================================
# Schritt 1: Verbindung prüfen
# =============================================================================
log "Prüfe Datenbank-Verbindung ($DB_HOST:$DB_PORT)..."

for i in $(seq 1 30); do
    if mysql -h "$DB_HOST" -P "$DB_PORT" -u root -p"$DB_ROOT_PASS" -e "SELECT 1" &>/dev/null; then
        log "Datenbank ist erreichbar!"
        break
    fi
    if [ "$i" -eq 30 ]; then
        err "Datenbank ist nach 30 Versuchen nicht erreichbar."
        exit 1
    fi
    echo "  Warte auf Datenbank... ($i/30)"
    sleep 1
done

# =============================================================================
# Schritt 2: Datenbank und Benutzer erstellen
# =============================================================================
log "Erstelle Datenbank und Benutzer..."

mysql -h "$DB_HOST" -P "$DB_PORT" -u root -p"$DB_ROOT_PASS" <<EOF
-- Datenbank erstellen
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Benutzer erstellen
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';

-- Berechtigungen
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';

-- Berechtigungen übernehmen
FLUSH PRIVILEGES;
EOF

log "Datenbank und Benutzer erstellt."

# =============================================================================
# Schritt 3: Schema anwenden
# =============================================================================
if [ -f "$SCHEMA_FILE" ]; then
    log "Wende Schema an: $SCHEMA_FILE"
    mysql -h "$DB_HOST" -P "$DB_PORT" -u root -p"$DB_ROOT_PASS" "$DB_NAME" < "$SCHEMA_FILE"
    log "Schema angewendet."
else
    warn "Schema-Datei nicht gefunden: $SCHEMA_FILE"
fi

# =============================================================================
# Schritt 4: Seed-Daten anwenden
# =============================================================================
if [ -f "$SEED_FILE" ]; then
    log "Wende Seed-Daten an: $SEED_FILE"
    mysql -h "$DB_HOST" -P "$DB_PORT" -u root -p"$DB_ROOT_PASS" "$DB_NAME" < "$SEED_FILE"
    log "Seed-Daten angewendet."
else
    warn "Seed-Datei nicht gefunden: $SEED_FILE"
fi

# =============================================================================
# Schritt 5: Status anzeigen
# =============================================================================
log ""
log "============================================================"
log "  ✅ Datenbank initialisiert!"
log "============================================================"
log ""
log "Verbindungsdaten:"
log "  Host:      $DB_HOST"
log "  Port:      $DB_PORT"
log "  Datenbank: $DB_NAME"
log "  Benutzer:  $DB_USER"
log "  Passwort:  $DB_PASSWORD"
log ""
log "Tabellen in der Datenbank:"
mysql -h "$DB_HOST" -P "$DB_PORT" -u root -p"$DB_ROOT_PASS" "$DB_NAME" -e "SHOW TABLES;" 2>/dev/null || true

echo ""
