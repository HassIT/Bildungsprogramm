-- =============================================================================
-- Thumbnail und Dokumente für Veranstaltungen
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE events
    ADD COLUMN IF NOT EXISTS thumbnail_path VARCHAR(500) NULL AFTER description;

CREATE TABLE IF NOT EXISTS event_documents (
    id              UUID         DEFAULT UUID() PRIMARY KEY,
    event_id        UUID         NOT NULL,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    file_path       VARCHAR(500) NOT NULL,
    file_name       VARCHAR(255),
    mime_type       VARCHAR(100),
    file_size_bytes BIGINT,
    sort_order      INT          DEFAULT 0,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP    NULL,
    CONSTRAINT fk_event_documents_event FOREIGN KEY (event_id)
        REFERENCES events(id) ON DELETE CASCADE,
    INDEX idx_event_documents_event (event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
