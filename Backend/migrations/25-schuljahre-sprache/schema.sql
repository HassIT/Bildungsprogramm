-- =============================================================================
-- Schuljahre: Sprache direkt am Schuljahr speichern.
-- Bestehende Schuljahre sind deutsch und erhalten Standardwert 'de'.
-- Inhalte/Dokumente werden über ihr Schuljahr gefiltert.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE school_years
    ADD COLUMN IF NOT EXISTS sprache VARCHAR(10) NOT NULL DEFAULT 'de' AFTER name,
    ADD INDEX IF NOT EXISTS idx_school_years_sprache (sprache);
