const questions = [
	{
		type: 'toggle',
		name: 'cleanDatabase',
		message: 'Delete all passkey authentication data and database structures?',
		initial: false,
		active: 'delete',
		inactive: 'keep'
	},
	{
		type: (_, values) => values.cleanDatabase === true || values.cleanDatabase === 'true' ? 'select' : null,
		name: 'database',
		message: 'Database containing passkey data',
		choices: [
			{ title: 'Cloudflare D1', value: 'd1' },
			{ title: 'SQLite', value: 'sqlite' },
			{ title: 'PostgreSQL', value: 'postgres' },
			{ title: 'MySQL', value: 'mysql' }
		]
	},
	{ type: (_, values) => (values.cleanDatabase === true || values.cleanDatabase === 'true') && values.database === 'd1' ? 'text' : null, name: 'dbConnector', message: 'D1 database name', initial: '' }
];

export default async ({ prompts }) => {
	const answers = await prompts(questions);
	return {
		cleanDatabase: false,
		database: '',
		dbConnector: '',
		...answers
	};
};
