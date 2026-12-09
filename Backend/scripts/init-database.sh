#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Datenbank initialisieren
# =============================================================================
# Kompatibilitäts-Wrapper: führt alle Migrationen in der richtigen Reihenfolge
# aus. Details siehe scripts/migrate.sh.
#
# Verwendung:
#   ./scripts/init-database.sh            # Docker-Container
#   ./scripts/init-database.sh --local    # lokaler mariadb-Client
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/migrate.sh" "${1:-docker}"
