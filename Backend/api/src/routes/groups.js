'use strict';

const crypto = require('node:crypto');
const express = require('express');
const db = require('../db');
const { requireAuth } = require('../auth');
const { HttpError, asyncHandler, requireString, requireUuid, sendData } = require('../http');

const router = express.Router();

function displayName(row) {
  return [row.firstName, row.lastName].filter((part) => part && part.trim()).join(' ').trim()
    || row.email;
}

function memberRow(row) {
  const entry = {
    groupId: row.group_id,
    userId: row.user_id,
    role: row.role,
    joinedAt: row.joined_at,
    firstName: row.first_name,
    lastName: row.last_name,
    email: row.email,
    barcodeCode: row.barcode_code,
  };
  return { ...entry, displayName: displayName(entry) };
}

function groupRow(row) {
  const entry = {
    id: row.id,
    name: row.name,
    description: row.description,
    ownerUserId: row.owner_user_id,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    memberCount: Number(row.member_count || 0),
    isOwner: Boolean(Number(row.is_owner)),
  };
  return entry;
}

async function loadGroupRow(id, userId) {
  return db.one(
    `SELECT g.*,
            (SELECT COUNT(*) FROM learning_group_members m WHERE m.group_id = g.id) AS member_count,
            (g.owner_user_id = ?) AS is_owner
     FROM learning_groups g
     JOIN learning_group_members me ON me.group_id = g.id AND me.user_id = ?
     WHERE g.id = ?`,
    [userId, userId, id],
  );
}

async function loadGroupDetail(id, userId) {
  const row = await loadGroupRow(id, userId);
  if (!row) return null;
  const members = await db.query(
    `SELECT m.group_id, m.user_id, m.role, m.joined_at,
            u.first_name, u.last_name, u.email, u.barcode_code
     FROM learning_group_members m
     JOIN users u ON u.id = m.user_id
     WHERE m.group_id = ? AND u.deleted_at IS NULL
     ORDER BY (m.role = 'owner') DESC, m.joined_at ASC, u.id ASC`,
    [id],
  );
  return { ...groupRow(row), members: members.map(memberRow) };
}

async function requireOwnerOrAdmin(req, id) {
  const group = await db.one(
    'SELECT id, owner_user_id FROM learning_groups WHERE id = ?',
    [id],
  );
  if (!group) throw new HttpError(404, 'not_found', 'Lerngruppe nicht gefunden.');
  if (Number(group.owner_user_id) !== Number(req.user.id) && req.user.role !== 'admin') {
    throw new HttpError(403, 'forbidden', 'Nur der Gruppenersteller darf diese Lerngruppe verwalten.');
  }
  return group;
}

/** Eigene Lerngruppen (Mitgliedschaften) auflisten. */
router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const rows = await db.query(
    `SELECT g.*,
            (SELECT COUNT(*) FROM learning_group_members m WHERE m.group_id = g.id) AS member_count,
            (g.owner_user_id = ?) AS is_owner
     FROM learning_groups g
     JOIN learning_group_members me ON me.group_id = g.id AND me.user_id = ?
     ORDER BY g.created_at DESC, g.name ASC`,
    [req.user.id, req.user.id],
  );
  sendData(res, rows.map(groupRow));
}));

/** Neue Lerngruppe anlegen; der Ersteller wird Eigentümer und Mitglied. */
router.post('/', requireAuth, asyncHandler(async (req, res) => {
  const name = requireString(req.body?.name, 'name', { max: 120 });
  let description = null;
  if (req.body?.description !== undefined && req.body.description !== null) {
    description = String(req.body.description).trim().slice(0, 500) || null;
  }
  const id = crypto.randomUUID();
  await db.query(
    'INSERT INTO learning_groups (id, name, description, owner_user_id) VALUES (?, ?, ?, ?)',
    [id, name, description, req.user.id],
  );
  await db.query(
    `INSERT INTO learning_group_members (group_id, user_id, role)
     VALUES (?, ?, 'owner')`,
    [id, req.user.id],
  );
  sendData(res.status(201), await loadGroupDetail(id, req.user.id));
}));

/** Details inklusive Mitglieder einer eigenen Lerngruppe. */
router.get('/:id', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const group = await loadGroupDetail(id, req.user.id);
  if (!group) throw new HttpError(404, 'not_found', 'Lerngruppe nicht gefunden.');
  sendData(res, group);
}));

/** Name/Beschreibung einer Lerngruppe ändern. */
router.patch('/:id', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  await requireOwnerOrAdmin(req, id);
  const updates = [];
  const params = [];
  if (req.body?.name !== undefined) {
    updates.push('name = ?');
    params.push(requireString(req.body.name, 'name', { max: 120 }));
  }
  if (req.body?.description !== undefined) {
    const description = req.body.description === null
      ? null
      : String(req.body.description).trim().slice(0, 500) || null;
    updates.push('description = ?');
    params.push(description);
  }
  if (updates.length) {
    params.push(id);
    await db.query(`UPDATE learning_groups SET ${updates.join(', ')} WHERE id = ?`, params);
  }
  sendData(res, await loadGroupDetail(id, req.user.id));
}));

/** Lerngruppe löschen (nur Eigentümer/Admin). */
router.delete('/:id', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  await requireOwnerOrAdmin(req, id);
  await db.query('DELETE FROM learning_groups WHERE id = ?', [id]);
  res.status(204).end();
}));

/** Mitglied per Barcode-Code, E-Mail oder Benutzer-ID hinzufügen. */
router.post('/:id/members', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  await requireOwnerOrAdmin(req, id);

  const code = typeof req.body?.code === 'string' ? req.body.code.trim().toUpperCase() : '';
  const email = typeof req.body?.email === 'string' ? req.body.email.trim() : '';
  const userId = req.body?.userId !== undefined ? Number.parseInt(req.body.userId, 10) : null;

  let member = null;
  if (code) {
    member = await db.one(
      `SELECT id, email, first_name, last_name, barcode_code
       FROM users WHERE UPPER(barcode_code) = ? AND deleted_at IS NULL LIMIT 1`,
      [code],
    );
  } else if (email) {
    member = await db.one(
      `SELECT id, email, first_name, last_name, barcode_code
       FROM users WHERE LOWER(email) = LOWER(?) AND deleted_at IS NULL LIMIT 1`,
      [email],
    );
  } else if (Number.isFinite(userId) && userId > 0) {
    member = await db.one(
      `SELECT id, email, first_name, last_name, barcode_code
       FROM users WHERE id = ? AND deleted_at IS NULL LIMIT 1`,
      [userId],
    );
  } else {
    throw new HttpError(
      400,
      'validation_error',
      'Bitte Barcode-Code, E-Mail oder userId eines Mitglieds angeben.',
    );
  }

  if (!member) {
    throw new HttpError(404, 'not_found', 'Kein Benutzer zu diesen Angaben gefunden.');
  }

  const existing = await db.one(
    'SELECT user_id FROM learning_group_members WHERE group_id = ? AND user_id = ?',
    [id, member.id],
  );
  if (!existing) {
    await db.query(
      `INSERT INTO learning_group_members (group_id, user_id, role)
       VALUES (?, ?, 'member')`,
      [id, member.id],
    );
  }
  const group = await loadGroupDetail(id, req.user.id);
  sendData(res.status(existing ? 200 : 201), group);
}));

/** Mitglied aus der Lerngruppe entfernen (Eigentümer/Admin oder selbst). */
router.delete('/:id/members/:userId', requireAuth, asyncHandler(async (req, res) => {
  const id = requireUuid(req.params.id, 'id');
  const userId = Number.parseInt(req.params.userId, 10);
  if (!Number.isInteger(userId) || userId <= 0) {
    throw new HttpError(400, 'validation_error', 'Benutzer-ID ist ungültig.');
  }

  const group = await db.one('SELECT id, owner_user_id FROM learning_groups WHERE id = ?', [id]);
  if (!group) throw new HttpError(404, 'not_found', 'Lerngruppe nicht gefunden.');
  const isOwnerOrAdmin = Number(group.owner_user_id) === Number(req.user.id)
    || req.user.role === 'admin';
  if (!isOwnerOrAdmin && Number(req.user.id) !== userId) {
    throw new HttpError(403, 'forbidden', 'Nur der Gruppenersteller darf Mitglieder entfernen.');
  }
  if (Number(group.owner_user_id) === userId) {
    throw new HttpError(400, 'validation_error', 'Der Gruppenersteller kann nicht entfernt werden.');
  }

  await db.query(
    'DELETE FROM learning_group_members WHERE group_id = ? AND user_id = ?',
    [id, userId],
  );
  const stillMember = await db.one(
    'SELECT user_id FROM learning_group_members WHERE group_id = ? AND user_id = ?',
    [id, req.user.id],
  );
  if (!stillMember) {
    res.status(204).end();
    return;
  }
  sendData(res, await loadGroupDetail(id, req.user.id));
}));

module.exports = router;
