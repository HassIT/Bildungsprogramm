-- =============================================================================
-- Kurs-Status: geplant / geschlossen / abgesagt
-- "geschlossen" wird automatisch gesetzt, sobald die maximale Teilnehmerzahl
-- erreicht ist; "abgesagt" wird manuell durch den Admin gesetzt.
-- =============================================================================

SET NAMES utf8mb4;

ALTER TABLE courses DROP CONSTRAINT IF EXISTS status;

ALTER TABLE courses
    MODIFY COLUMN status VARCHAR(20) NOT NULL DEFAULT 'geplant'
        CHECK (status IN ('geplant', 'geschlossen', 'abgesagt'));

-- Alte Statuswerte (entwurf/aktiv/pausiert/beendet) auf "geplant" abbilden.
UPDATE courses
SET status = 'geplant'
WHERE status NOT IN ('geplant', 'geschlossen', 'abgesagt');

-- Bereits voll belegte Kurse als geschlossen markieren.
UPDATE courses c
SET c.status = 'geschlossen'
WHERE c.status = 'geplant'
  AND c.max_participants > 0
  AND (SELECT COUNT(*) FROM course_bookings b WHERE b.course_id = c.id) >= c.max_participants;
