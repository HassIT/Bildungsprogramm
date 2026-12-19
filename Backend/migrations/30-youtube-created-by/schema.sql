-- =============================================================================
-- YouTube-Kanäle: Erfasser für Löschberechtigung speichern
-- =============================================================================
-- Importe dürfen vom Erfasser, dessen Stellvertretern und Administratoren
-- gelöscht werden. Dazu wird der anlegende Benutzer am Kanal gespeichert.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE youtube_channels
    ADD COLUMN IF NOT EXISTS created_by INT UNSIGNED NULL
        COMMENT 'Benutzer, der den Kanal-Import erfasst hat' AFTER sprache,
    ADD INDEX IF NOT EXISTS idx_yt_channels_created_by (created_by);
