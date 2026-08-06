---
to: src/lib/modules/auth/passkey/auth-client.ts
---
import { createAuthClient } from 'better-auth/svelte';
import { anonymousClient } from 'better-auth/client/plugins';
import { passkeyClient } from '@better-auth/passkey/client';
import { getSiteConfig } from '$lib/helpers/siteConfig';
import { getPasskeyConfig } from './shared';

function baseURL(): string {
	if (typeof window !== 'undefined') return window.location.origin;
	const url = getSiteConfig()?.url;
	return typeof url === 'string' ? new URL(url).origin : '';
}

export const authClient = createAuthClient({
	baseURL: baseURL(),
	basePath: getPasskeyConfig().route ?? '/auth',
	fetchOptions: { credentials: 'include' },
	plugins: [anonymousClient(), passkeyClient()]
});

async function restoreRequest(path: string, body: object): Promise<any> {
	const response = await fetch(`${baseURL()}/webauthn/restore${path}`, {
		method: 'POST',
		headers: { 'content-type': 'application/json' },
		credentials: 'include',
		body: JSON.stringify(body)
	});
	const payload = await response.json().catch(() => ({}));
	if (!response.ok) throw new Error(payload.message ?? `Recovery failed (${response.status})`);
	return payload;
}

export const restoreInit = () => restoreRequest('/init', {});
export const restoreComplete = (restoreId: string) => restoreRequest('/complete', { restoreId });

