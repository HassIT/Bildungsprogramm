-- =============================================================================
-- YouTube-Kanäle: Kanal-Import und automatisches Einordnen von Videos
-- =============================================================================
-- Nutzer geben eine YouTube-Kanal-URL ein → Videos werden geparst,
-- inhaltlich analysiert und automatisch den passenden Wissensknoten
-- im Wissensbaum zugeordnet (nicht unter dem Kanalnamen gebündelt).
--
-- Tabellen:
--   youtube_channels   – importierte Kanäle mit Import-Status
--   youtube_channel_videos – die pro Kanal geholt Videos (mit Analyse-Status)
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- YouTube-Kanäle (importierte Kanäle)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS youtube_channels (
    id                  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    kanal_id            VARCHAR(30)   NULL COMMENT 'YouTube Channel ID',
    kanal_name          VARCHAR(255)  NOT NULL,
    kanal_url           VARCHAR(500)  NOT NULL,
    kanal_banner        VARCHAR(500)  NULL,
    kanal_beschreibung  TEXT          NULL,
    sprache             VARCHAR(10)   NOT NULL DEFAULT 'de',
    status              ENUM('pending', 'importing', 'analysing', 'done', 'failed')
                                  NOT NULL DEFAULT 'pending',
    fortschritt         TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0–100 %',
    nachricht           VARCHAR(255)  NULL COMMENT 'Fortschrittsnachricht',
    video_count         INT UNSIGNED  NOT NULL DEFAULT 0,
    fehler              TEXT          NULL,
    created_at          TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    finished_at         DATETIME      NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_yt_channels_kanal_id (kanal_id),
    INDEX idx_yt_channels_status (status),
    INDEX idx_yt_channels_name (kanal_name),
    INDEX idx_yt_channels_sprache (sprache)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- YouTube-Kanal-Videos (pro Kanal importiert, mit Zuordnungsstatus)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS youtube_channel_videos (
    id                  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    kanal_id            INT UNSIGNED NOT NULL,
    video_id            VARCHAR(32)   NOT NULL COMMENT 'YouTube Video ID',
    titel               VARCHAR(500)  NOT NULL,
    beschreibung        TEXT          NULL,
    transkript          LONGTEXT      NULL,
    kanal               VARCHAR(100)  NOT NULL,
    dauer               VARCHAR(10)   NULL,
    thumbnail_url       VARCHAR(500)  NULL,
    url                 VARCHAR(500)  NOT NULL,
    sprache             VARCHAR(10)   NOT NULL DEFAULT 'de',
    sprachen            VARCHAR(255)  NOT NULL DEFAULT '' COMMENT 'Kommagetrennte Sprachen inkl. Übersetzungsmöglichkeiten',
    empfohlenes_mindestalter TINYINT UNSIGNED NULL COMMENT 'Empfohlenes Mindestalter in Jahren',
    aufrufe             INT UNSIGNED  NULL,
    veroeffentlicht     DATETIME      NULL,

    -- Analyse & Zuordnung
    analyse_status      ENUM('pending', 'analyzing', 'assigned', 'skipped')
                                  NOT NULL DEFAULT 'pending',
    assigned_tree_id    INT           NULL COMMENT 'Zugeordneter Wissensknoten',
    zugeordnetes_fach   VARCHAR(255)  NULL COMMENT 'Zugeordnetes Fachgebiet (automatisch)',
    ahtext              TEXT          NULL COMMENT 'Zusammenfassung für Analyse',

    CONSTRAINT fk_ch_video_kanal FOREIGN KEY (kanal_id)
        REFERENCES youtube_channels(id) ON DELETE CASCADE,
    UNIQUE KEY unique_ch_video (video_id),
    INDEX idx_ch_video_kanal (kanal_id),
    INDEX idx_ch_video_analyse (analyse_status),
    INDEX idx_ch_video_assigned (assigned_tree_id),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fremdschlüssel zum Wissensbaum hinzufügen (falls youtube_videos noch verwendet)
-- Die neuen Kanal-Videos verweisen auf joshua_tree via assigned_tree_id in der
-- gleichen Tabelle.
