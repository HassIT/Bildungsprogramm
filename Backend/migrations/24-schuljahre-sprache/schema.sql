-- =============================================================================
-- Schuljahre: Sprache für Inhalte (Videos, Dokumente, Tests usw.) ergänzen.
-- Bestehende Inhalte sind deutsch und erhalten Standardwert 'de'.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE school_year_items
    ADD COLUMN IF NOT EXISTS sprache VARCHAR(10) NOT NULL DEFAULT 'de' AFTER content_type,
    ADD INDEX IF NOT EXISTS idx_sy_items_sprache (sprache);
