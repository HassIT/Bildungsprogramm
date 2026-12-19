#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Datenbank-Migrationen anwenden
# =============================================================================
# Wendet alle Schema- und Seed-Dateien in der richtigen Reihenfolge an.
# Die Skripte sind idempotent und können gefahrlos erneut ausgeführt werden.
#
# Verwendung:
#   ./scripts/migrate.sh                 # nutzt den Docker-Container bdp_mariadb
#   ./scripts/migrate.sh --local         # nutzt lokalen mariadb-Client
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'
log()  { echo -e "${GREEN}[MIGRATE]${NC} $1"; }
err()  { echo -e "${RED}[MIGRATE]${NC} $1" >&2; }

# .env laden (falls vorhanden)
if [ -f "$BACKEND_DIR/.env" ]; then
    set -a
    # shellcheck disable=SC1090
    . "$BACKEND_DIR/.env"
    set +a
fi

DB_NAME="${DB_NAME:-bildungsprogramm}"
DB_ROOT_PASSWORD="${DB_ROOT_PASSWORD:-bildungsprogramm_root}"
CONTAINER="${DB_CONTAINER:-bdp_mariadb}"
MODE="${1:-docker}"

MIGRATIONS=(
    "00-joshua-tree-rename/schema.sql"
    "01-schema/schema.sql"
    "03-joshua-tree/schema.sql"
    "10-grenzen-des-wissens/schema.sql"
    "08-auth/schema.sql"
    "09-bookings/schema.sql"
    "11-erklaervideo/schema.sql"
    "12-youtube-channels/schema.sql"
    "13-youtube-analyse/schema.sql"
    "14-course-categories/schema.sql"
    "15-course-status/schema.sql"
    "16-course-creator/schema.sql"
    "17-event-media/schema.sql"
    "18-user-barcode/schema.sql"
    "19-wissen-challenge/schema.sql"
    "20-challenge-topics-groups/schema.sql"
    "21-wissensbaum-erweiterung/schema.sql"
    "22-user-profile/schema.sql"
    "23-schuljahre/schema.sql"
    "24-schuljahre-sprache/schema.sql"
    "25-schuljahre-sprache/schema.sql"
    "26-wissensbaum-sprache/schema.sql"
    "27-verstandene-sprachen/schema.sql"
    "28-youtube-sprachen/schema.sql"
    "29-wissensbaum-sprachen/schema.sql"
    "30-youtube-created-by/schema.sql"
    "31-youtube-urls/schema.sql"
    "02-seed/seed.sql"
    "03-joshua-tree/seed.sql"
    "04-youtube/seed.sql"
    "10-grenzen-des-wissens/seed.sql"
    "05-content/seed.sql"
    "06-media/seed.sql"
    "07-geo/seed.sql"
    "08-auth/seed.sql"
    "21-wissensbaum-erweiterung/seed.sql"
)

run_sql() {
    local file="$1"
    if [ "$MODE" = "--local" ]; then
        MYSQL_PWD="$DB_ROOT_PASSWORD" mariadb \
            -h "${DB_HOST:-127.0.0.1}" -P "${DB_PORT:-3306}" \
            -u root "$DB_NAME" < "$file"
    else
        docker exec -i -e MYSQL_PWD="$DB_ROOT_PASSWORD" "$CONTAINER" \
            mariadb -u root "$DB_NAME" < "$file"
    fi
}

for migration in "${MIGRATIONS[@]}"; do
    file="$BACKEND_DIR/migrations/$migration"
    if [ ! -f "$file" ]; then
        err "Migration nicht gefunden: $file"
        exit 1
    fi
    log "Wende an: $migration"
    run_sql "$file"
done

log "Alle Migrationen erfolgreich angewendet."
