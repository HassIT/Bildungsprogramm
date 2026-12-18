-- =============================================================================
-- Schuljahre: Schuljahre, einem Fach aus dem Wissensbaum zugeordnete Inhalte
-- (Dokumente, Videos, Tests, Sonstiges) inklusive interaktiver Quiz-Tests.
-- =============================================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS school_years (
    id           UUID         DEFAULT UUID() PRIMARY KEY,
    name         VARCHAR(120) NOT NULL,
    sprache      VARCHAR(10)  NOT NULL DEFAULT 'de',
    start_date   DATE         NULL,
    end_date     DATE         NULL,
    is_active    TINYINT(1)   NOT NULL DEFAULT 0,
    created_by   INT UNSIGNED NULL,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_school_years_creator FOREIGN KEY (created_by)
        REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_school_years_active (is_active, name),
    INDEX idx_school_years_sprache (sprache)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS school_year_items (
    id               UUID         DEFAULT UUID() PRIMARY KEY,
    school_year_id   UUID         NOT NULL,
    tree_id          INT          NOT NULL,
    content_type     ENUM('dokument', 'video', 'test', 'sonstiges') NOT NULL DEFAULT 'dokument',
    sprache          VARCHAR(10)  NOT NULL DEFAULT 'de',
    title            VARCHAR(255) NOT NULL,
    description      TEXT         NULL,
    file_path        VARCHAR(500) NULL,
    file_name        VARCHAR(255) NULL,
    mime_type        VARCHAR(150) NULL,
    file_size_bytes  BIGINT UNSIGNED NULL,
    video_url        VARCHAR(1000) NULL,
    created_by       INT UNSIGNED NULL,
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at       DATETIME     NULL,
    CONSTRAINT fk_school_year_items_year FOREIGN KEY (school_year_id)
        REFERENCES school_years(id) ON DELETE CASCADE,
    CONSTRAINT fk_school_year_items_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE RESTRICT,
    CONSTRAINT fk_school_year_items_creator FOREIGN KEY (created_by)
        REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_sy_items_year (school_year_id, deleted_at),
    INDEX idx_sy_items_tree (tree_id),
    INDEX idx_sy_items_type (content_type),
    INDEX idx_sy_items_sprache (sprache)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS school_year_quiz_questions (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id      UUID         NOT NULL,
    prompt       TEXT         NOT NULL,
    explanation  TEXT         NULL,
    sort_order   INT          NOT NULL DEFAULT 1,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sy_questions_item FOREIGN KEY (item_id)
        REFERENCES school_year_items(id) ON DELETE CASCADE,
    INDEX idx_sy_questions_item (item_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS school_year_quiz_options (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    question_id  INT UNSIGNED NOT NULL,
    text         VARCHAR(500) NOT NULL,
    is_correct   TINYINT(1)   NOT NULL DEFAULT 0,
    sort_order   INT          NOT NULL DEFAULT 1,
    CONSTRAINT fk_sy_options_question FOREIGN KEY (question_id)
        REFERENCES school_year_quiz_questions(id) ON DELETE CASCADE,
    INDEX idx_sy_options_question (question_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
