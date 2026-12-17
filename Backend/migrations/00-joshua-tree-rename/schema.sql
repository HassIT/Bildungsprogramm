-- =============================================================================
-- Umbenennung: jushua_tree -> joshua_tree
-- =============================================================================
-- Bestehende Datenbanken umbenennen, ohne Daten zu verlieren.
-- Auf einer frischen Datenbank ist dies ein No-op; dort legt
-- 03-joshua-tree/schema.sql die Tabelle joshua_tree neu an.
-- =============================================================================

SET NAMES utf8mb4;

SET @has_old := (
    SELECT COUNT(*)
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'jushua_tree'
);
SET @has_new := (
    SELECT COUNT(*)
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'joshua_tree'
);
SET @rename_sql := IF(
    @has_old = 1 AND @has_new = 0,
    'RENAME TABLE jushua_tree TO joshua_tree',
    'SELECT 1'
);
PREPARE rename_stmt FROM @rename_sql;
EXECUTE rename_stmt;
DEALLOCATE PREPARE rename_stmt;
