---
to: src/lib/modules/auth/passkey/auth.ts
---
import { getRequestEvent } from '$app/server';
import { env } from '$env/dynamic/private';
import { passkey } from '@better-auth/passkey';
import { betterAuth, type BetterAuthPlugin } from 'better-auth';
import { anonymous } from 'better-auth/plugins';
import { sveltekitCookies, svelteKitHandler } from 'better-auth/svelte-kit';
import { corepassPasskey, type CorePassPluginOptions } from 'better-auth-corepass-passkey';
import { getSiteConfig } from '$lib/helpers/siteConfig';
import { getPasskeyConfig } from './shared';

function secret(platform?: unknown): string {
	const platformEnv = (platform as { env?: Record<string, unknown> } | undefined)?.env;
	const value = platformEnv?.AUTH_SECRET ?? platformEnv?.BETTER_AUTH_SECRET ?? env.AUTH_SECRET ?? env.BETTER_AUTH_SECRET;
	if (typeof value !== 'string' || value.length < 32) {
		throw new Error('Set AUTH_SECRET or BETTER_AUTH_SECRET to at least 32 characters.');
	}
	return value;
}

function origin(request?: Request): string {
	if (request) return new URL(request.url).origin;
	const configured = getPasskeyConfig().origin ?? getSiteConfig()?.url;
	if (typeof configured !== 'string') throw new Error('Set site config url or auth.passkey.origin.');
	return new URL(configured).origin;
}

export function createAuth(database: any, request?: Request, platform?: unknown) {
	const config = getPasskeyConfig();
	const authOrigin = origin(request);
	const corepassOptions: CorePassPluginOptions = {
		finalize: config.finalize,
		requireRegistrationEmail: config.requireRegistrationEmail,
		requireEmail: config.requireEmail,
		requireAtLeastOneEmail: config.requireAtLeastOneEmail,
		requireO18y: config.requireO18y,
		requireO21y: config.requireO21y,
		requireKyc: config.requireKyc,
		allowOnlyBackedUp: config.allowOnlyBackedUp,
		allowNetwork: config.allowNetwork,
		timestampWindowMs: config.timestampWindowMs,
		deleteAccountWithoutPasskeyAfterMs: config.deleteAccountWithoutPasskeyAfterMs,
		restoreChallengeExpiryMs: config.restoreChallengeExpiryMs,
		signaturePath: config.signaturePath,
		restoreSignaturePath: config.restoreSignaturePath,
		allowedAaguids: config.allowedAaguids,
		supportedAlgorithmIDs: config.supportedAlgorithmIDs
	};
	return betterAuth({
		database,
		baseURL: authOrigin,
		basePath: config.route ?? '/auth',
		secret: secret(platform),
		advanced: { cookiePrefix: 'mota-passkey' },
		session: { expiresIn: config.sessionMaxAge ?? 604800 },
		plugins: [
			anonymous(),
			passkey({
				origin: authOrigin,
				rpID: config.rpId ?? new URL(authOrigin).hostname,
				rpName: config.rpName ?? getSiteConfig()?.title ?? 'MOTA',
				authenticatorSelection: {
					authenticatorAttachment: config.authenticatorAttachment,
					residentKey: config.residentKey,
					userVerification: config.userVerification
				}
			}),
			corepassPasskey(corepassOptions) as BetterAuthPlugin,
			sveltekitCookies(() => getRequestEvent())
		]
	});
}

export { svelteKitHandler };

