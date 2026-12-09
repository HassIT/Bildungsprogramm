-- =============================================================================
-- Bildungsprogramm – Docker Init-Skript
-- =============================================================================
-- Wird automatisch von MariaDB beim ersten Start ausgeführt.
--
-- Datenbank und Benutzer werden bereits vom offiziellen MariaDB-Entrypoint
-- anhand der Umgebungsvariablen MYSQL_DATABASE / MYSQL_USER / MYSQL_PASSWORD
-- erstellt. Dieses Skript stellt nur die Zeichensatz-Einstellungen sicher.
-- Schema und Seed-Daten werden über scripts/migrate.sh angewendet.
-- =============================================================================

SET NAMES utf8mb4;

SELECT 'Bildungsprogramm: Basisdatenbank bereit' AS status;
