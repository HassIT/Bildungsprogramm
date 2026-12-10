'use strict';

const db = require('./db');
const { HttpError } = require('./http');

/** Liest den Bearer-Token aus dem Authorization-Header und lädt den Benutzer. */
async function resolveUser(req) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (!token) return null;
  return db.one(
    `SELECT id, email, first_name AS firstName, last_name AS lastName, role
     FROM users
     WHERE auth_token = ? AND token_expires_at > NOW()`,
    [token],
  );
}

/** Erzwingt einen angemeldeten Benutzer. */
async function requireAuth(req, _res, next) {
  try {
    const user = await resolveUser(req);
    if (!user) throw new HttpError(401, 'unauthenticated', 'Nicht authentifiziert.');
    req.user = user;
    next();
  } catch (error) {
    next(error);
  }
}

/** Erzwingt einen Benutzer mit der Rolle "admin". */
async function requireAdmin(req, _res, next) {
  try {
    const user = await resolveUser(req);
    if (!user) throw new HttpError(401, 'unauthenticated', 'Nicht authentifiziert.');
    if (user.role !== 'admin') {
      throw new HttpError(403, 'forbidden', 'Nur Administratoren dürfen diesen Vorgang ausführen.');
    }
    req.user = user;
    next();
  } catch (error) {
    next(error);
  }
}

module.exports = { resolveUser, requireAuth, requireAdmin };
