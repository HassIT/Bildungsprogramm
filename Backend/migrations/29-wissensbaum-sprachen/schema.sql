-- =============================================================================
-- Wissensbaum: Wissensbereiche mehreren Sprachen zuordnen
-- =============================================================================
-- Ein Wissensbereich bleibt eine ID (joshua_tree.id). Über diese Zuordnung
-- kann er in mehreren Sprachen verfügbar sein. Die Profilsprachen entscheiden,
-- welche Bereiche und Beiträge ein Benutzer sieht.
-- =============================================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS joshua_tree_sprachen (
    tree_id      INT         NOT NULL,
    sprache      VARCHAR(10) NOT NULL,
    created_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (tree_id, sprache),
    INDEX idx_tree_sprachen_sprache (sprache),
    CONSTRAINT fk_tree_sprachen_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bestehende Wissensbereiche sind aktuell in ihrer bisherigen Sprache verfügbar.
INSERT IGNORE INTO joshua_tree_sprachen (tree_id, sprache)
SELECT id, sprache FROM joshua_tree;
