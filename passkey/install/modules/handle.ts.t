---
to: src/lib/modules/auth/passkey/handle.ts
---
import type { Handle } from '@sveltejs/kit';
import { handlePasskeyDataRoute } from 'better-auth-corepass-passkey/passkey-data-route';
import { createAuth, svelteKitHandler } from './auth';
import { getAuthDatabase } from './db';
import { getPasskeyConfig } from './shared';

export const authHandle: Handle = async ({ event, resolve }) => {
	const database = await getAuthDatabase(event);
	const auth = createAuth(database, event.request, event.platform);
	const result = await auth.api.getSession({ headers: event.request.headers });
	(event.locals as any).session = result?.session && result?.user
		? {
				user: { ...result.user, userId: result.user.id },
				expires: new Date(result.session.expiresAt).toISOString(),
				provider: 'passkey'
			}
		: null;

	const corepassResponse = await handlePasskeyDataRoute(event.request, {
		handler: request => auth.handler(request),
		basePath: getPasskeyConfig().route ?? '/auth'
	});
	if (corepassResponse) return corepassResponse;
	return svelteKitHandler({ auth, event, resolve, building: false });
};

