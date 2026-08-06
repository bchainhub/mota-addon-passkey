---
to: src/lib/modules/auth/passkey/client.ts
---
import { authClient, restoreComplete, restoreInit } from './auth-client';
import { getPasskeyConfig, safeRedirect } from './shared';

function configuredRedirect(action: 'login' | 'register' | 'logout'): string {
	const config = getPasskeyConfig();
	const query = typeof window !== 'undefined' ? new URLSearchParams(window.location.search).get('redirect') : null;
	return safeRedirect(query, safeRedirect(config.redirect?.[action], '/'));
}

export async function startRegistrationFlow(options: { email?: string } = {}): Promise<boolean> {
	const email = options.email?.trim();
	const anonymous = await authClient.signIn.anonymous((email ? { email } : undefined) as any);
	if (anonymous.error) throw new Error(anonymous.error.message ?? 'Registration could not be started.');
	const result = await authClient.passkey.addPasskey({ name: getPasskeyConfig().rpName ?? 'MOTA' });
	if (result.error) throw new Error(result.error.message ?? 'Passkey could not be registered.');
	if (getPasskeyConfig().finalize !== 'after') window.location.assign(configuredRedirect('register'));
	return true;
}

export async function startLoginFlow(options: { redirectTo?: string } = {}): Promise<void> {
	const result = await authClient.signIn.passkey();
	if (result.error) throw new Error(result.error.message ?? 'Passkey sign-in failed.');
	window.location.assign(safeRedirect(options.redirectTo, configuredRedirect('login')));
}

export async function startLogoutFlow(): Promise<void> {
	await authClient.signOut();
	window.location.assign(configuredRedirect('logout'));
}

export async function initRecovery() {
	const challenge = await restoreInit() as { restoreId: string; expiresAt: number; signaturePath: string };
	const endpoint = `${window.location.origin}/webauthn/restore`;
	const deepLink = `corepass://passkey-restore?restoreId=${encodeURIComponent(challenge.restoreId)}&url=${encodeURIComponent(endpoint)}&signaturePath=${encodeURIComponent(challenge.signaturePath)}`;
	return {
		...challenge,
		deepLink,
		poll: () => restoreComplete(challenge.restoreId),
		async registerPasskey() {
			const result = await authClient.passkey.addPasskey({ name: getPasskeyConfig().rpName ?? 'MOTA' });
			if (result.error) throw new Error(result.error.message ?? 'New passkey could not be registered.');
		}
	};
}
