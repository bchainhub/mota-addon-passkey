#!/usr/bin/env bash
set -euo pipefail

if [[ -f pnpm-lock.yaml ]]; then
	PM="pnpm"
	INSTALL=(pnpm add)
elif [[ -f yarn.lock ]]; then
	PM="yarn"
	INSTALL=(yarn add)
elif [[ -f bun.lock || -f bun.lockb ]]; then
	PM="bun"
	INSTALL=(bun add)
else
	PM="npm"
	INSTALL=(npm install)
fi

PACKAGES=(better-auth@^1.6.25 @better-auth/passkey@^1.6.25 better-auth-corepass-passkey@^0.1.32 qrcode)
case "<%= database %>" in
	sqlite) PACKAGES+=(better-sqlite3 @types/better-sqlite3) ;;
	postgres) PACKAGES+=(pg @types/pg) ;;
	mysql) PACKAGES+=(mysql2) ;;
esac
"${INSTALL[@]}" "${PACKAGES[@]}"

node --input-type=module -e "
	import fs from 'node:fs';
	const file = '.gitignore';
	const rule = '/_migrations/';
	const source = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '';
	const lines = source.split(/\r?\n/);
	if (!lines.some(line => /^\\/_migrations(?:\\/|\\*|$)/.test(line.trim()))) {
		const prefix = source && !source.endsWith('\\n') ? '\\n' : '';
		fs.appendFileSync(file, prefix + '\\n# Non-publishable migrations\\n' + rule + '\\n');
	}
"

if [[ "<%= runMigration %>" == "true" ]]; then
	case "<%= database %>" in
		d1)
			if [[ -z "<%= d1Database %>" ]]; then
				echo "[passkey] Migration created at _migrations/<%= migrationName %>."
				echo "[passkey] Apply it with: npx wrangler d1 execute <database> --file _migrations/<%= migrationName %> --remote"
			else
				npx wrangler d1 execute "<%= d1Database %>" --file "_migrations/<%= migrationName %>" --remote
			fi
			;;
		*)
			if [[ -z "${AUTH_DB_URL:-}" ]]; then
				echo "[passkey] AUTH_DB_URL is not set; migration was generated but not applied."
				echo "[passkey] Set AUTH_DB_URL and run: npx @better-auth/cli@latest migrate --config src/lib/modules/auth/passkey/auth-cli.ts"
			else
				npx @better-auth/cli@latest migrate --config src/lib/modules/auth/passkey/auth-cli.ts --yes
			fi
			;;
	esac
fi

echo "[passkey] Installed. Set a 32+ character AUTH_SECRET and configure the selected database in your deployment."
