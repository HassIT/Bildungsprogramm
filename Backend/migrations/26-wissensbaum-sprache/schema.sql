-- =============================================================================
-- Wissensbaum: Sprache pro Eintrag/Knoten ergänzen.
-- Bestehende Einträge sind deutsch und erhalten Standardwert 'de'.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE joshua_tree
    ADD COLUMN IF NOT EXISTS sprache VARCHAR(10) NOT NULL DEFAULT 'de' AFTER status,
    ADD INDEX IF NOT EXISTS idx_tree_sprache (sprache);
