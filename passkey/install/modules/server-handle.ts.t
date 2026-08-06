---
to: src/lib/modules/auth/passkey/server-handle.ts
---
import type { Handle } from '@sveltejs/kit';

let moduleHandle: Promise<Handle> | undefined;

export const authHandle: Handle = async (input) => {
	moduleHandle ??= import('./handle').then(module => module.authHandle);
	return (await moduleHandle)(input);
};

