-- =============================================================================
-- Wissen-Challenge: Zugriffe auf Wissensknoten und "kapiert"-Status pro Benutzer
-- =============================================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS user_tree_access (
    id                 INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id            INT UNSIGNED NOT NULL,
    tree_id            INT          NOT NULL,
    view_count         INT UNSIGNED NOT NULL DEFAULT 1,
    first_accessed_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_accessed_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    understood         TINYINT(1)   NOT NULL DEFAULT 0,
    understood_at      DATETIME     NULL,
    UNIQUE KEY uq_user_tree_access (user_id, tree_id),
    INDEX idx_uta_tree (tree_id),
    CONSTRAINT fk_user_tree_access_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_tree_access_tree FOREIGN KEY (tree_id)
        REFERENCES joshua_tree(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
