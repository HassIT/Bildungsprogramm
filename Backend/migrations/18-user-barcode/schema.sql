-- =============================================================================
-- Eindeutiger Barcode pro Benutzer + Stellvertreter-Regelung
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS barcode_code VARCHAR(32) NULL AFTER role,
    ADD COLUMN IF NOT EXISTS deputies_enabled TINYINT(1) NOT NULL DEFAULT 1 AFTER barcode_code;

-- Bestehende Benutzer erhalten einen eindeutigen, lesbaren Code (BDP-XXXX-XXXX).
UPDATE users
SET barcode_code = CONCAT(
    'BDP-',
    UPPER(SUBSTRING(SHA2(id, 256), 1, 4)),
    '-',
    UPPER(SUBSTRING(SHA2(id, 256), 5, 4))
)
WHERE barcode_code IS NULL OR barcode_code = '';

CREATE UNIQUE INDEX IF NOT EXISTS unique_users_barcode_code ON users (barcode_code);

-- Stellvertreter: deputy_user_id darf Buchungen von user_id stornieren.
-- event_id NULL = dauerhaft für alle Termine, sonst nur für diesen Termin.
CREATE TABLE IF NOT EXISTS user_deputies (
    id              UUID         DEFAULT UUID() PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL,
    deputy_user_id  INT UNSIGNED NOT NULL,
    event_id        UUID         NULL,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_deputies_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_deputies_deputy FOREIGN KEY (deputy_user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_deputies_event FOREIGN KEY (event_id)
        REFERENCES events(id) ON DELETE CASCADE,
    CONSTRAINT chk_user_deputies_not_self CHECK (user_id <> deputy_user_id),
    INDEX idx_user_deputies_user (user_id),
    INDEX idx_user_deputies_deputy (deputy_user_id),
    INDEX idx_user_deputies_event (event_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
