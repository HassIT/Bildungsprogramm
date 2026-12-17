-- =============================================================================
-- Benutzer-Autorisierung und Geolocation (Schema)
-- =============================================================================

CREATE TABLE IF NOT EXISTS users (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(512) NOT NULL,
    password_salt   VARCHAR(64)  NOT NULL,
    first_name      VARCHAR(100) DEFAULT NULL,
    last_name       VARCHAR(100) DEFAULT NULL,
    phone           VARCHAR(32)  DEFAULT NULL,
    avatar_path     VARCHAR(500) DEFAULT NULL,
    role            VARCHAR(32)  NOT NULL DEFAULT 'teilnehmer',
    auth_token      VARCHAR(128) DEFAULT NULL,
    token_expires_at DATETIME   DEFAULT NULL,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      DATETIME     DEFAULT NULL,
    INDEX idx_email (email),
    INDEX idx_token (auth_token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS geolocation_logs (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id     INT UNSIGNED NOT NULL,
    latitude    DECIMAL(10, 7) NOT NULL,
    longitude   DECIMAL(10, 7) NOT NULL,
    accuracy    FLOAT UNSIGNED DEFAULT NULL,
    recorded_at DATETIME     NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_time (user_id, recorded_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
