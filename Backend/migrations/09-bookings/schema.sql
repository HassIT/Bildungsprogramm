-- =============================================================================
-- Kurs-Buchungen (Berechtigung: angemeldete Benutzer)
-- =============================================================================

CREATE TABLE IF NOT EXISTS course_bookings (
    id         UUID        DEFAULT UUID() PRIMARY KEY,
    user_id    INT UNSIGNED NOT NULL,
    course_id  UUID        NOT NULL,
    status     VARCHAR(20) NOT NULL DEFAULT 'gebucht',
    created_at TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_booking_course FOREIGN KEY (course_id)
        REFERENCES courses(id) ON DELETE CASCADE,
    UNIQUE KEY unique_booking (user_id, course_id),
    INDEX idx_booking_course (course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
