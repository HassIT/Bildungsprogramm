-- =============================================================================
-- Benutzerprofil: Profilbild (relativer Pfad im Medienverzeichnis)
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS avatar_path VARCHAR(500) NULL
        COMMENT 'Pfad zum Profilbild, relativ zum Medienverzeichnis' AFTER phone,
    ADD COLUMN IF NOT EXISTS verstandene_sprachen VARCHAR(100) NOT NULL DEFAULT 'de'
        COMMENT 'Kommagetrennte Sprachcodes, die der Benutzer versteht' AFTER avatar_path;
