---
to: src/lib/modules/auth/passkey/shared.ts
---
import { getSiteConfig } from '$lib/helpers/siteConfig';

export type PasskeyConfig = {
	database?: 'd1' | 'sqlite' | 'postgres' | 'mysql';
	route?: string;
	paths?: { login?: string; register?: string; recover?: string };
	redirect?: { login?: string; register?: string; logout?: string };
	origin?: string;
	rpId?: string;
	rpName?: string;
	authenticatorAttachment?: 'platform' | 'cross-platform';
	residentKey?: 'required' | 'preferred' | 'discouraged';
	userVerification?: 'required' | 'preferred' | 'discouraged';
	finalize?: 'immediate' | 'after';
	requestRegistrationEmail?: boolean;
	requireRegistrationEmail?: boolean;
	requireEmail?: boolean;
	requireAtLeastOneEmail?: boolean;
	requireO18y?: boolean;
	requireO21y?: boolean;
	requireKyc?: boolean;
	allowOnlyBackedUp?: boolean;
	allowNetwork?: readonly ('mainnet' | 'testnet' | 'enterprise')[] | true | false;
	sessionMaxAge?: number;
	timestampWindowMs?: number;
	deleteAccountWithoutPasskeyAfterMs?: number;
	restoreChallengeExpiryMs?: number;
	signaturePath?: string;
	restoreSignaturePath?: string;
	allowedAaguids?: string | string[] | false;
	supportedAlgorithmIDs?: number[] | false;
};

export function getPasskeyConfig(): PasskeyConfig {
	const auth = getSiteConfig()?.modules?.auth as { passkey?: PasskeyConfig } | undefined;
	return auth?.passkey ?? {};
}

function isLocalPath(value: string | null | undefined): value is string {
	if (!value || !value.startsWith('/') || value.startsWith('//') || value.includes('\\')) return false;

	try {
		return new URL(value, 'https://local.invalid').origin === 'https://local.invalid';
	} catch {
		return false;
	}
}

export function safeRedirect(value: string | null | undefined, fallback = '/'): string {
	if (isLocalPath(value)) return value;
	return isLocalPath(fallback) ? fallback : '/';
}
