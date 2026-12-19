-- =============================================================================
-- YouTube-Kanäle: Import-Sprache und Übersetzungssprachen je Video
-- =============================================================================
-- Kanäle legen beim Import ihre Sprache fest. Videos speichern zusätzlich alle
-- unterstützten Sprachen, in die sie übersetzt werden können, als
-- kommagetrennte Liste in `sprachen` (inklusive Original-/Importsprache).
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE youtube_channels
    ADD COLUMN IF NOT EXISTS sprache VARCHAR(10) NOT NULL DEFAULT 'de'
        COMMENT 'Beim Import gewählte Sprache des Kanals' AFTER kanal_beschreibung,
    ADD INDEX IF NOT EXISTS idx_yt_channels_sprache (sprache);

ALTER TABLE youtube_channel_videos
    ADD COLUMN IF NOT EXISTS sprachen VARCHAR(255) NOT NULL DEFAULT ''
        COMMENT 'Kommagetrennte Sprachen inkl. Übersetzungsmöglichkeiten' AFTER sprache;

ALTER TABLE youtube_videos
    ADD COLUMN IF NOT EXISTS sprachen VARCHAR(255) NOT NULL DEFAULT ''
        COMMENT 'Kommagetrennte Sprachen inkl. Übersetzungsmöglichkeiten' AFTER sprache;

-- Bestehende Einträge mindestens mit ihrer bisherigen Sprache befüllen.
UPDATE youtube_channel_videos SET sprachen = sprache WHERE sprachen = '';
UPDATE youtube_videos SET sprachen = sprache WHERE sprachen = '';
