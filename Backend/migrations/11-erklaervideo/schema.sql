-- =============================================================================
-- Erklär-Videos: Auftrags-Scheduler und fertige Videos
-- =============================================================================
-- Jeder Erklär-Video-Auftrag (Prompt + Referenzbilder/-video) landet in der
-- Tabelle `scheduler` und wird asynchron von einem Worker abgearbeitet.
-- Das fertige MP4 wird zusätzlich in `erklaervideo` abgelegt (Ordner:
-- api/media/erklaervideo/).
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Scheduler: asynchrone Aufträge
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS scheduler (
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    typ           VARCHAR(50)     NOT NULL DEFAULT 'erklaervideo',
    status        ENUM('queued', 'running', 'done', 'failed', 'cancelled')
                                  NOT NULL DEFAULT 'queued',
    fortschritt   TINYINT UNSIGNED NOT NULL DEFAULT 0,
    nachricht     VARCHAR(255)    NULL,
    prompt        TEXT            NOT NULL,
    titel         VARCHAR(255)    NULL,
    dauer_sekunden INT UNSIGNED   NULL COMMENT 'Gewünschte Videolänge in Sekunden',
    eingaben      LONGTEXT        NULL COMMENT 'JSON-Liste der Uploads',
    ergebnis_id   BIGINT UNSIGNED NULL,
    fehler        TEXT            NULL,
    created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    started_at    DATETIME        NULL,
    finished_at   DATETIME        NULL,
    PRIMARY KEY (id),
    INDEX idx_scheduler_status (status, id),
    INDEX idx_scheduler_typ (typ)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Erklaervideo: fertige Videos
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erklaervideo (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    scheduler_id    BIGINT UNSIGNED NULL,
    titel           VARCHAR(255)    NOT NULL,
    prompt          TEXT            NULL,
    sprachtext      TEXT            NULL COMMENT 'Lokal erzeugter TTS-Sprechtext',
    dateiname       VARCHAR(255)    NOT NULL,
    thumbnail       VARCHAR(255)    NULL,
    mime_type       VARCHAR(100)    NOT NULL DEFAULT 'video/mp4',
    dauer_sekunden  DECIMAL(8,2)    NULL,
    groesse_bytes   BIGINT UNSIGNED NULL,
    breite          INT UNSIGNED    NULL,
    hoehe           INT UNSIGNED    NULL,
    status          ENUM('fertig', 'fehler') NOT NULL DEFAULT 'fertig',
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_erklaervideo_dateiname (dateiname),
    INDEX idx_erklaervideo_created (created_at),
    CONSTRAINT fk_erklaervideo_scheduler FOREIGN KEY (scheduler_id)
        REFERENCES scheduler (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nachträgliche Spalte für ältere Installationen (idempotent).
ALTER TABLE scheduler ADD COLUMN IF NOT EXISTS titel VARCHAR(255) NULL AFTER prompt;
ALTER TABLE scheduler ADD COLUMN IF NOT EXISTS dauer_sekunden INT UNSIGNED NULL AFTER titel;
ALTER TABLE scheduler ADD COLUMN IF NOT EXISTS eingaben LONGTEXT NULL AFTER dauer_sekunden;

-- Nachträgliche Spalte für ältere Installationen (idempotent).
ALTER TABLE erklaervideo ADD COLUMN IF NOT EXISTS sprachtext TEXT NULL AFTER prompt;
