'use strict';

class HttpError extends Error {
  constructor(status, code, message, details) {
    super(message);
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

/** Validiert eine UUID (String). */
function isUuid(value) {
  return typeof value === 'string' &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value);
}

/** Wandelt eine Query-Zahl robust um (mit Grenzen). */
function intParam(value, fallback, { min = 0, max = Number.MAX_SAFE_INTEGER } = {}) {
  const parsed = Number.parseInt(value, 10);
  if (!Number.isFinite(parsed)) return fallback;
  return Math.min(Math.max(parsed, min), max);
}

/** Standard-Pagination aus der Query lesen. */
function pagination(req, { defaultLimit = 20, maxLimit = 100 } = {}) {
  const limit = intParam(req.query.limit, defaultLimit, { min: 1, max: maxLimit });
  const offset = intParam(req.query.offset, 0, { min: 0 });
  return { limit, offset };
}

/** Baut WHERE-Bedingungen und Parameter aus einer Liste von Filtern. */
function buildWhere(filters) {
  const clauses = [];
  const params = [];
  for (const filter of filters) {
    if (filter.value === undefined || filter.value === null || filter.value === '') continue;
    clauses.push(filter.sql);
    // Statische Bedingungen (z. B. "deleted_at IS NULL") haben keine
    // Platzhalter und dürfen daher keine Parameter verbrauchen.
    if (!filter.sql.includes('?')) continue;
    if (Array.isArray(filter.value)) {
      params.push(...filter.value);
    } else {
      params.push(filter.value);
    }
  }
  return {
    sql: clauses.length ? `WHERE ${clauses.join(' AND ')}` : '',
    params,
  };
}

/** Erzwingt einen gültigen UUID-Parameter. */
function requireUuid(value, name) {
  if (!isUuid(value)) {
    throw new HttpError(400, 'validation_error', `${name} muss eine gültige UUID sein.`);
  }
  return value;
}

/** Erzwingt einen nicht-leeren String. */
function requireString(value, name, { max = 500 } = {}) {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new HttpError(400, 'validation_error', `${name} ist erforderlich.`);
  }
  if (value.length > max) {
    throw new HttpError(400, 'validation_error', `${name} darf maximal ${max} Zeichen lang sein.`);
  }
  return value.trim();
}

/** Express-Wrapper für async-Handler. */
function asyncHandler(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next);
}

/** Einheitliche Erfolgsantwort. */
function sendData(res, data, meta) {
  const body = { data };
  if (meta) body.meta = meta;
  res.json(body);
}

module.exports = {
  HttpError,
  asyncHandler,
  buildWhere,
  intParam,
  isUuid,
  pagination,
  requireString,
  requireUuid,
  sendData,
};
