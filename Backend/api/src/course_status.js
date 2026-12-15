'use strict';

const db = require('./db');

const COURSE_STATUS = ['geplant', 'geschlossen', 'abgesagt'];

/**
 * Synchronisiert den Kurs-Status mit der Auslastung:
 * - "abgesagt" bleibt bestehen (manuell durch Admin).
 * - Max. Teilnehmer erreicht → "geschlossen".
 * - Sonst → "geplant".
 */
async function syncCourseStatus(courseId) {
  const course = await db.one(
    `SELECT id, status, max_participants AS maxParticipants
     FROM courses
     WHERE id = ? AND deleted_at IS NULL`,
    [courseId],
  );
  if (!course) return null;
  if (course.status === 'abgesagt') return 'abgesagt';

  const row = await db.one(
    'SELECT COUNT(*) AS count FROM course_bookings WHERE course_id = ?',
    [courseId],
  );
  const max = Number(course.maxParticipants || 0);
  const next = max > 0 && Number(row.count) >= max ? 'geschlossen' : 'geplant';

  if (next !== course.status) {
    await db.query('UPDATE courses SET status = ? WHERE id = ?', [next, courseId]);
  }
  return next;
}

module.exports = { COURSE_STATUS, syncCourseStatus };
