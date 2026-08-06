---
to: src/lib/modules/auth/passkey/auth-cli.ts
---
import { passkey } from '@better-auth/passkey';
import { betterAuth } from 'better-auth';
import { anonymous } from 'better-auth/plugins';
import { corepassPasskey } from 'better-auth-corepass-passkey';

const type = process.env.AUTH_DB_TYPE ?? '<%= database %>';
const url = process.env.AUTH_DB_URL;
if (!url) throw new Error('AUTH_DB_URL is required to run Better Auth migrations.');

let database: any;
const loadDriver = (name: string): Promise<any> => import(name);
if (type === 'sqlite') {
	const { default: Database } = await loadDriver('better-sqlite3');
	database = new Database(url.replace(/^file:/, ''));
} else if (type === 'postgres') {
	const { Pool } = await loadDriver('pg');
	database = new Pool({ connectionString: url });
} else if (type === 'mysql') {
	database = (await loadDriver('mysql2/promise')).createPool(url);
} else {
	throw new Error('For D1, apply _migrations/mota-passkey/0001-passkey-auth.sqlite.sql with Wrangler.');
}

export const auth = betterAuth({
	database,
	baseURL: process.env.BETTER_AUTH_URL ?? 'http://localhost:5173',
	basePath: '<%= authPath %>',
	secret: process.env.AUTH_SECRET ?? process.env.BETTER_AUTH_SECRET ?? 'migration-only-secret-at-least-32-characters',
	plugins: [
		anonymous(),
		passkey({ rpID: process.env.PASSKEY_RP_ID ?? 'localhost', rpName: '<%= rpName %>', origin: process.env.BETTER_AUTH_URL ?? 'http://localhost:5173' }),
		corepassPasskey()
	]
});
