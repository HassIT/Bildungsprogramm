-- =============================================================================
-- Challenge-Erweiterung: Themenzuordnung für Events/Erklärvideos,
-- Zugriffsprotokollierung pro Benutzer und eigene Lerngruppen
-- =============================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- Events und Erklärvideos erhalten eine Zuordnung zum Wissensbaum.
-- topic_source = 'auto' (Textabgleich) oder 'manual' (Erfasser/Stellvertreter).
-- ---------------------------------------------------------------------------
ALTER TABLE events
    ADD COLUMN IF NOT EXISTS tree_id INT NULL AFTER description,
    ADD COLUMN IF NOT EXISTS topic_source VARCHAR(20) NULL AFTER tree_id,
    ADD COLUMN IF NOT EXISTS created_by INT UNSIGNED NULL AFTER topic_source;

ALTER TABLE erklaervideo
    ADD COLUMN IF NOT EXISTS tree_id INT NULL AFTER sprachtext,
    ADD COLUMN IF NOT EXISTS topic_source VARCHAR(20) NULL AFTER tree_id,
    ADD COLUMN IF NOT EXISTS created_by INT UNSIGNED NULL AFTER topic_source;

-- Scheduler-Aufträge tragen Themenzuordnung und Erfasser bis zum fertigen Video.
ALTER TABLE scheduler
    ADD COLUMN IF NOT EXISTS tree_id INT NULL AFTER titel,
    ADD COLUMN IF NOT EXISTS topic_source VARCHAR(20) NULL AFTER tree_id,
    ADD COLUMN IF NOT EXISTS created_by INT UNSIGNED NULL AFTER topic_source;

CREATE INDEX IF NOT EXISTS idx_events_tree ON events (tree_id);
CREATE INDEX IF NOT EXISTS idx_erklaervideo_tree ON erklaervideo (tree_id);

-- ---------------------------------------------------------------------------
-- Zugriffe auf Events/Erklärvideos: Ansicht, Buchung und "kapiert"-Status.
-- content_id ist TEXT, weil Events UUIDs und Erklärvideos Zahlen nutzen.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_content_access (
    id                 INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id            INT UNSIGNED NOT NULL,
    content_type       ENUM('event', 'erklaervideo') NOT NULL,
    content_id         VARCHAR(64)  NOT NULL,
    view_count         INT UNSIGNED NOT NULL DEFAULT 1,
    first_accessed_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_accessed_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    understood         TINYINT(1)   NOT NULL DEFAULT 0,
    understood_at      DATETIME     NULL,
    UNIQUE KEY uq_user_content_access (user_id, content_type, content_id),
    INDEX idx_uca_content (content_type, content_id),
    CONSTRAINT fk_user_content_access_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Eigene Lerngruppen (Wissens-/Protokollgruppen) mit Mitgliederverwaltung.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS learning_groups (
    id             UUID         DEFAULT UUID() PRIMARY KEY,
    name           VARCHAR(120) NOT NULL,
    description    VARCHAR(500) NULL,
    owner_user_id  INT UNSIGNED NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_learning_groups_owner FOREIGN KEY (owner_user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_learning_groups_owner (owner_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS learning_group_members (
    group_id    UUID         NOT NULL,
    user_id     INT UNSIGNED NOT NULL,
    role        ENUM('owner', 'member') NOT NULL DEFAULT 'member',
    joined_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (group_id, user_id),
    INDEX idx_lgm_user (user_id),
    CONSTRAINT fk_lgm_group FOREIGN KEY (group_id)
        REFERENCES learning_groups(id) ON DELETE CASCADE,
    CONSTRAINT fk_lgm_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
