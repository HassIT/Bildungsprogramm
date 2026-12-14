-- =============================================================================
-- YouTube-Import: KI-Analyse, Prüfstatus und Zuordnungs-Metadaten
-- =============================================================================

SET NAMES utf8mb4;

-- Status "review" für unsichere KI-Zuordnungen (< Konfidenzschwelle).
ALTER TABLE youtube_channel_videos
    MODIFY COLUMN analyse_status
        ENUM('pending', 'analyzing', 'assigned', 'review', 'skipped')
        NOT NULL DEFAULT 'pending';

ALTER TABLE youtube_channel_videos
    ADD COLUMN IF NOT EXISTS vorgeschlagener_tree_id INT NULL
        COMMENT 'Vorschlag der KI, noch nicht übernommen' AFTER assigned_tree_id,
    ADD COLUMN IF NOT EXISTS konfidenz DECIMAL(3,2) NULL
        COMMENT 'Konfidenz der KI-Zuordnung (0–1)' AFTER zugeordnetes_fach,
    ADD COLUMN IF NOT EXISTS analyse_notiz TEXT NULL
        COMMENT 'Begründung der KI bzw. des Regel-Fallbacks' AFTER konfidenz,
    ADD COLUMN IF NOT EXISTS assigned_at DATETIME NULL
        COMMENT 'Zeitpunkt der Übernahme in den Wissensbaum' AFTER analyse_notiz;

CREATE INDEX IF NOT EXISTS idx_ch_video_vorschlag
    ON youtube_channel_videos (vorgeschlagener_tree_id);

-- Titel aus Kanal-Importen können länger als 255 Zeichen sein.
ALTER TABLE youtube_videos
    MODIFY COLUMN titel VARCHAR(500) NOT NULL;
