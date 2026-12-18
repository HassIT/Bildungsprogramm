-- =============================================================================
-- Benutzerprofil: Sprachen, die der Benutzer versteht (Mehrfachauswahl).
-- Kommagetrennte Sprachcodes, standardmäßig Deutsch ('de').
-- Unabhängig von der UI-Sprache; Vorbereitung für spätere Wissensbaum-Suchen.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS verstandene_sprachen VARCHAR(100) NOT NULL DEFAULT 'de'
        COMMENT 'Kommagetrennte Sprachcodes, die der Benutzer versteht' AFTER avatar_path;
