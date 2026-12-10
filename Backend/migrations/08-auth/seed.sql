-- =============================================================================
-- Demo-Benutzer für den Login (idempotent)
-- =============================================================================
-- Passwörter sind mit PBKDF2-SHA512 (100000 Iterationen, 16-Byte-Salt)
-- gehasht – exakt wie in Backend/api/src/routes/users.js.
--
-- Zugangsdaten:
--   admin@bildungsprogramm.local  /  Admin1234!   (Rolle: admin)
--   test@example.com              /  Test1234!    (Rolle: teilnehmer)
-- =============================================================================

INSERT INTO users (email, password_hash, password_salt, first_name, last_name, role)
VALUES
  ('admin@bildungsprogramm.local',
   'a9fd07b5e07a273affdbeab58091ad86912274a28fc720da61633a0008892787ccc810f0815dc4765f41656c7d1fff5dfe0ebe491e2fb8600c8a8a159512ce4d',
   '67a920337b66c98d58cb7e8794ab68fe',
   'Admin', 'User', 'admin'),
  ('test@example.com',
   'aceb71cf92068e43565cb0f7279a4a201834240e1f1ec69c88f5a7d4e7c21f9eae99a02aaca17680b48e89a8209322fecf9f074da22fa186a1e7b6df779d5720',
   '3a5896f0559232494df79a85063c6649',
   'Test', 'User', 'teilnehmer')
ON DUPLICATE KEY UPDATE
  password_hash = VALUES(password_hash),
  password_salt = VALUES(password_salt),
  first_name    = VALUES(first_name),
  last_name     = VALUES(last_name),
  role          = VALUES(role);
