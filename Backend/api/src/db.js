'use strict';

const mysql = require('mysql2/promise');
const config = require('./config');

const pool = mysql.createPool({
  ...config.db,
  waitForConnections: true,
  queueLimit: 0,
  charset: 'utf8mb4',
  dateStrings: true,
  decimalNumbers: true,
});

/** Führt eine Abfrage aus und liefert alle Zeilen. */
async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params);
  return rows;
}

/** Liefert die erste Zeile oder null. */
async function one(sql, params = []) {
  const rows = await query(sql, params);
  return rows[0] || null;
}

/** Prüft die Datenbank-Verbindung. */
async function ping() {
  await pool.query('SELECT 1');
}

/** Schließt den Pool (für sauberes Herunterfahren). */
async function close() {
  await pool.end();
}

module.exports = { pool, query, one, ping, close };
