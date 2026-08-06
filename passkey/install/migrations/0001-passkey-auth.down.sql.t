---
to: _migrations/mota-passkey/0001-passkey-auth.down.sql
---
DROP TABLE IF EXISTS "restore_challenge";
DROP TABLE IF EXISTS "corepass_profile";
DROP TABLE IF EXISTS "passkey";
DROP TABLE IF EXISTS "verification";
DROP TABLE IF EXISTS "account";
DROP TABLE IF EXISTS "session";
DROP TABLE IF EXISTS "user";

