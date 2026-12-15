-- =============================================================================
-- Erfasser (Ersteller) eines Kurses
-- Nur der Erfasser oder ein Admin darf den Kurs ändern/absagen.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE courses
    ADD COLUMN IF NOT EXISTS created_by INT(11) NULL AFTER status,
    ADD INDEX IF NOT EXISTS idx_courses_created_by (created_by);

-- Bestehende Kurse dem ersten Admin als Erfasser zuordnen.
UPDATE courses
SET created_by = (SELECT id FROM users WHERE role = 'admin' ORDER BY id ASC LIMIT 1)
WHERE created_by IS NULL;
