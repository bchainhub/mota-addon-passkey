#!/usr/bin/env bash
set -euo pipefail

MANIFEST=".mota-addons/passkey.json"
LOGIN_PATH="/login"
REGISTER_PATH="/register"
RECOVER_PATH="/recover"
MIGRATION_NAME=""
if [[ -f "$MANIFEST" ]]; then
	LOGIN_PATH="$(node -e "const m=require('./$MANIFEST'); process.stdout.write(m.loginPath)")"
	REGISTER_PATH="$(node -e "const m=require('./$MANIFEST'); process.stdout.write(m.registerPath)")"
	RECOVER_PATH="$(node -e "const m=require('./$MANIFEST'); process.stdout.write(m.recoverPath)")"
	MIGRATION_NAME="$(node -e "const m=require('./$MANIFEST'); process.stdout.write(m.migrationName || '')")"
fi
if [[ -n "$MIGRATION_NAME" ]]; then
	MIGRATION_FILE="_migrations/$MIGRATION_NAME"
	ROLLBACK_FILE="_migrations/down/$MIGRATION_NAME"
else
	MIGRATION_FILE="_migrations/mota-passkey/0001-passkey-auth.sqlite.sql"
	ROLLBACK_FILE="_migrations/mota-passkey/0001-passkey-auth.down.sql"
fi

for route in "$LOGIN_PATH" "$REGISTER_PATH" "$RECOVER_PATH"; do
	file="src/routes/[[lang]]${route}/+page.svelte"
	rm -f "$file"
	rmdir "src/routes/[[lang]]${route}" 2>/dev/null || true
done

rm -rf src/lib/modules/auth/passkey
rm -f "$MANIFEST"
rmdir .mota-addons 2>/dev/null || true

if [[ "<%= cleanDatabase %>" == "true" ]]; then
	case "<%= typeof database === 'undefined' ? '' : database %>" in
		d1)
			if [[ -z "<%= typeof dbConnector === 'undefined' ? '' : dbConnector %>" ]]; then
				echo "[passkey] D1 database name was blank; database cleanup was not run."
				exit 1
			fi
			npx wrangler d1 execute "<%= typeof dbConnector === 'undefined' ? '' : dbConnector %>" --file "$ROLLBACK_FILE" --remote
			;;
		sqlite)
			if [[ -z "${AUTH_DB_URL:-}" ]]; then echo "AUTH_DB_URL is required for cleanup."; exit 1; fi
			ROLLBACK_FILE="$ROLLBACK_FILE" node --input-type=module -e "import Database from 'better-sqlite3'; import fs from 'node:fs'; const db=new Database(process.env.AUTH_DB_URL.replace(/^file:/,'')); db.exec(fs.readFileSync(process.env.ROLLBACK_FILE,'utf8')); db.close();"
			;;
		postgres)
			if [[ -z "${AUTH_DB_URL:-}" ]]; then echo "AUTH_DB_URL is required for cleanup."; exit 1; fi
			ROLLBACK_FILE="$ROLLBACK_FILE" node --input-type=module -e "import pg from 'pg'; import fs from 'node:fs'; const pool=new pg.Pool({connectionString:process.env.AUTH_DB_URL}); await pool.query(fs.readFileSync(process.env.ROLLBACK_FILE,'utf8')); await pool.end();"
			;;
		mysql)
			if [[ -z "${AUTH_DB_URL:-}" ]]; then echo "AUTH_DB_URL is required for cleanup."; exit 1; fi
			node --input-type=module -e "import mysql from 'mysql2/promise'; const db=await mysql.createConnection(process.env.AUTH_DB_URL); await db.query('SET FOREIGN_KEY_CHECKS=0'); for(const table of ['restore_challenge','corepass_profile','passkey','verification','account','session','user']) await db.query('DROP TABLE IF EXISTS \`'+table+'\`'); await db.query('SET FOREIGN_KEY_CHECKS=1'); await db.end();"
			;;
	esac
fi

if [[ -f pnpm-lock.yaml ]]; then
	pnpm remove better-auth @better-auth/passkey better-auth-corepass-passkey qrcode better-sqlite3 @types/better-sqlite3 pg @types/pg mysql2 2>/dev/null || true
elif [[ -f yarn.lock ]]; then
	yarn remove better-auth @better-auth/passkey better-auth-corepass-passkey qrcode better-sqlite3 @types/better-sqlite3 pg @types/pg mysql2 2>/dev/null || true
elif [[ -f bun.lock || -f bun.lockb ]]; then
	bun remove better-auth @better-auth/passkey better-auth-corepass-passkey qrcode better-sqlite3 @types/better-sqlite3 pg @types/pg mysql2 2>/dev/null || true
else
	npm uninstall better-auth @better-auth/passkey better-auth-corepass-passkey qrcode better-sqlite3 @types/better-sqlite3 pg @types/pg mysql2 2>/dev/null || true
fi

rm -f "$MIGRATION_FILE" "$ROLLBACK_FILE"
rmdir _migrations/mota-passkey 2>/dev/null || true
rmdir _migrations/down 2>/dev/null || true
rmdir _migrations 2>/dev/null || true
echo "[passkey] Uninstalled."
