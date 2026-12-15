-- =============================================================================
-- Kurs-Kategorien mit Prüfstatus
-- =============================================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS course_categories (
    id          INT(11)      NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'in_pruefung',
    created_at  TIMESTAMP    NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP    NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY unique_category_name (name),
    INDEX idx_category_status (status),
    CONSTRAINT chk_category_status
        CHECK (status IN ('geprueft', 'in_pruefung', 'abgelehnt'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Muss zur Kollation der courses-Tabelle passen (JOIN über category).
ALTER TABLE course_categories
    CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Bereits verwendete Kategorien gelten als geprüft.
INSERT IGNORE INTO course_categories (name, status, reviewed_at)
SELECT DISTINCT TRIM(category), 'geprueft', NOW()
FROM courses
WHERE category IS NOT NULL AND TRIM(category) <> '';

INSERT IGNORE INTO course_categories (name, status, reviewed_at)
VALUES ('allgemein', 'geprueft', NOW());
