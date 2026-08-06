---
to: src/lib/modules/auth/passkey/index.ts
---
export { authClient } from './auth-client';
export { initRecovery, startLoginFlow, startLogoutFlow, startRegistrationFlow } from './client';
export { getPasskeyConfig } from './shared';
export type { PasskeyConfig } from './shared';

