const validPath = (value) =>
	/^\/(?:[A-Za-z0-9_-]+(?:\/[A-Za-z0-9_-]+)*)?$/.test(String(value))
		? true
		: 'Use an absolute local path containing only letters, numbers, hyphens, and underscores.';

export default [
	{ type: 'text', name: 'loginPath', message: 'Login page path (begin with /)', initial: '/login', validate: validPath },
	{ type: 'text', name: 'registerPath', message: 'Registration page path (begin with /)', initial: '/register', validate: validPath },
	{ type: 'text', name: 'recoverPath', message: 'Recovery page path (begin with /)', initial: '/recover', validate: validPath },
	{ type: 'text', name: 'authPath', message: 'Better Auth API base path (begin with /)', initial: '/auth', validate: validPath },
	{ type: 'text', name: 'successPath', message: 'Redirect after successful authentication', initial: '/', validate: validPath },
	{
		type: 'select',
		name: 'database',
		message: 'Authentication database',
		choices: [
			{ title: 'Cloudflare D1', value: 'd1' },
			{ title: 'SQLite', value: 'sqlite' },
			{ title: 'PostgreSQL', value: 'postgres' },
			{ title: 'MySQL', value: 'mysql' }
		],
		initial: 0
	},
	{ type: (prev) => prev === 'd1' ? 'text' : null, name: 'dbConnector', message: 'D1 binding name', initial: 'DB' },
	{ type: (prev, values) => values.database === 'd1' ? 'text' : null, name: 'd1Database', message: 'D1 database name (for migration)', initial: '' },
	{ type: 'text', name: 'rpName', message: 'Passkey relying-party name', initial: 'MOTA' },
	{ type: 'text', name: 'rpId', message: 'Relying-party ID (blank = site URL hostname)', initial: '' },
	{
		type: 'select',
		name: 'finalize',
		message: 'Finalize registration',
		choices: [
			{ title: 'After CorePass enrichment (enables recovery)', value: 'after' },
			{ title: 'Immediately', value: 'immediate' }
		],
		initial: 0
	},
	{ type: 'toggle', name: 'requireRegistrationEmail', message: 'Require email on registration form?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'toggle', name: 'requireEmail', message: 'Require verified CorePass email?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'toggle', name: 'requireO18y', message: 'Require age 18+ assertion?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'toggle', name: 'requireO21y', message: 'Require age 21+ assertion?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'toggle', name: 'requireKyc', message: 'Require KYC assertion?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'toggle', name: 'allowOnlyBackedUp', message: 'Require backed-up CorePass?', initial: false, active: 'yes', inactive: 'no' },
	{ type: 'number', name: 'sessionMaxAge', message: 'Session lifetime (seconds)', initial: 604800 },
	{ type: 'number', name: 'timestampWindowMs', message: 'Signature timestamp window (ms)', initial: 600000 },
	{ type: 'number', name: 'registrationTimeoutMs', message: 'Incomplete registration timeout (ms)', initial: 300000 },
	{ type: 'number', name: 'recoveryTimeoutMs', message: 'Recovery challenge timeout (ms)', initial: 300000 },
	{ type: 'toggle', name: 'runMigration', message: 'Run the database migration now?', initial: true, active: 'yes', inactive: 'no' }
];
