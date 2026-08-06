---
to: src/lib/modules/auth/passkey/db.ts
---
import { env } from '$env/dynamic/private';
import { getPasskeyConfig } from './shared';

type Platform = { env?: Record<string, unknown> };
let cachedDatabase: unknown;

const loadDriver = (name: string): Promise<any> => import(/* @vite-ignore */ name);

export async function getAuthDatabase(event: { platform?: Platform }): Promise<unknown> {
	const config = getPasskeyConfig();
	const type = config.database ?? 'd1';
	if (type === 'd1') {
		const binding = env.AUTH_DB_CONNECTOR?.trim() || '<%= dbConnector %>';
		const database = event.platform?.env?.[binding];
		if (!database) throw new Error(`Missing Cloudflare D1 binding "${binding}".`);
		return database;
	}
	if (cachedDatabase) return cachedDatabase;
	const url = env.AUTH_DB_URL?.trim();
	if (!url) throw new Error('AUTH_DB_URL is required for SQLite, PostgreSQL, and MySQL.');

	if (type === 'sqlite') {
		const { default: Database } = await loadDriver('better-sqlite3');
		cachedDatabase = new Database(url.replace(/^file:/, ''));
	} else if (type === 'postgres') {
		const { Pool } = await loadDriver('pg');
		cachedDatabase = new Pool({ connectionString: url });
	} else {
		const mysql = await loadDriver('mysql2/promise');
		cachedDatabase = mysql.createPool(url);
	}
	return cachedDatabase;
}
