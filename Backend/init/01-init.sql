-- =============================================================================
# Bildungsprogramm – Docker Init-Skript
# =============================================================================
# Wird automatisch von MariaDB beim ersten Start ausgeführt.
# Erstellt Datenbank und Benutzer. Schema und Seed-Daten werden
# über die Migration-Dateien separat angewendet.
# =============================================================================

-- Datenbank erstellen (wenn noch nicht vorhanden)
CREATE DATABASE IF NOT EXISTS bildungsprogramm
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Benutzer erstellen (wenn noch nicht vorhanden)
CREATE USER IF NOT EXISTS 'bp_user'@'%' IDENTIFIED BY 'bp_secret_2026';
CREATE USER IF NOT EXISTS 'bp_user'@'localhost' IDENTIFIED BY 'bp_secret_2026';

-- Berechtigungen
GRANT ALL PRIVILEGES ON bildungsprogramm.* TO 'bp_user'@'%';
GRANT ALL PRIVILEGES ON bildungsprogramm.* TO 'bp_user'@'localhost';

-- Berechtigungen übernehmen
FLUSH PRIVILEGES;
