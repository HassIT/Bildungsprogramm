-- =============================================================================
-- Wissensbaum-Erweiterung und empfohlenes Mindestalter für Videos
-- =============================================================================
-- Ergänzt den Wissensbaum um fehlende Themenzweige (Sport & Fitness,
-- Ernährung & Kochen, Medizin & Gesundheit, Sprache & Literatur,
-- Kinder & Vorschule, Wirtschaft, Basteln & DIY) und speichert je Video ein
-- empfohlenes Mindestalter.
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Empfohlenes Mindestalter je Video
-- ---------------------------------------------------------------------------
ALTER TABLE youtube_channel_videos
    ADD COLUMN IF NOT EXISTS empfohlenes_mindestalter TINYINT UNSIGNED NULL
        COMMENT 'Empfohlenes Mindestalter in Jahren' AFTER sprache;

ALTER TABLE youtube_videos
    ADD COLUMN IF NOT EXISTS empfohlenes_mindestalter TINYINT UNSIGNED NULL
        COMMENT 'Empfohlenes Mindestalter in Jahren' AFTER sprache;
