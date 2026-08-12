# MOTA CorePass Passkey Addon

Adds complete passwordless CorePass authentication to a MOTA SvelteKit application:

- browser passkey login;
- anonymous-bootstrap registration followed by passkey creation and CorePass enrichment;
- CorePass-signed recovery for a lost passkey;
- Better Auth, Passkey, and `better-auth-corepass-passkey` server integration;
- configurable routes, relying-party settings, policy gates, sessions, and database;
- database migrations and a reversible uninstaller.

The addon follows the module contract in `mota-dapp`: the existing server hook loads
`src/lib/modules/auth/passkey/server.ts`, while navbar actions load the client flow from
`src/lib/modules/auth/passkey/index.ts`. It does not replace the CMS hook.

## Requirements

- A MOTA/SvelteKit project created from a current `mota-dapp` / `dapp-starter`.
- Node.js 20 or later (Node 22+ is recommended for current Better Auth).
- HTTPS in production. WebAuthn permits plain HTTP only on localhost.
- A persistent database: Cloudflare D1, SQLite, PostgreSQL, or MySQL.
- A 32-character or longer `AUTH_SECRET` (or `BETTER_AUTH_SECRET`).
- The MOTA addon command supplied by `dapp-starter`.

## Install

Run from the target MOTA project:

```bash
npx addon bchainhub/mota-addon-passkey passkey install
```

Pin a release for reproducible builds:

```bash
npx addon bchainhub/mota-addon-passkey#0.1.0 passkey install
```

The installer asks for:

- login, registration, recovery, Better Auth API, and success paths;
- database type and D1 binding/database names when applicable;
- relying-party name and optional RP ID;
- registration finalization mode;
- email, age, KYC, backup, session, signature-window, and timeout settings;
- whether to apply the migration immediately.

Defaults create `/login`, `/register`, `/recover`, and `/auth`.

### Installed packages

The installer uses the target project's package manager and adds:

- `better-auth`
- `@better-auth/passkey`
- `better-auth-corepass-passkey`
- `qrcode`
- the selected driver: `better-sqlite3`, `pg`, or `mysql2` (D1 needs no driver)

### Generated files

```text
.mota-addons/passkey.json
_migrations/<next-sequence>_passkey_auth.sql
_migrations/down/<next-sequence>_passkey_auth.sql
src/lib/modules/auth/passkey/
src/routes/[[lang]]/<configured-login-path>/+page.svelte
src/routes/[[lang]]/<configured-register-path>/+page.svelte
src/routes/[[lang]]/<configured-recover-path>/+page.svelte
```

The addon also merges `modules.auth` into `vite.config.ts`. All passkey settings remain
editable there after installation. Security migrations use MOTA's non-publishable
`_migrations` convention, and the installer ensures that directory is gitignored.
It also composes a `common.logout` item into `themeConfig.navbar.authItems`, the logged-in
user dropdown. Existing navbar and authenticated-menu items are preserved.

## Environment

Generate a secret:

```bash
openssl rand -base64 32
```

Set:

```dotenv
AUTH_SECRET=replace-with-a-32-character-or-longer-secret
AUTH_DB_CONNECTOR=DB
AUTH_DB_URL=file:./data/auth.sqlite
```

`AUTH_DB_CONNECTOR` is only used for D1 and defaults to the binding chosen during
installation. `AUTH_DB_URL` is required for SQLite, PostgreSQL, or MySQL:

```dotenv
# SQLite
AUTH_DB_URL=file:./data/auth.sqlite

# PostgreSQL
AUTH_DB_URL=postgresql://user:password@host:5432/database

# MySQL
AUTH_DB_URL=mysql://user:password@host:3306/database
```

For Cloudflare D1, declare the same binding in Wrangler:

```jsonc
{
  "d1_databases": [
    {
      "binding": "DB",
      "database_name": "mota-auth",
      "database_id": "your-database-id"
    }
  ]
}
```

Do not expose `AUTH_SECRET` or database credentials through public environment variables.

## Database migration

For D1, the installer stores the SQLite-compatible security schema in the non-publishable
`_migrations` directory. The rollback is stored under `_migrations/down`. These files are
gitignored and intentionally separate from Wrangler's publishable `migrations` stream.
To apply it later:

```bash
npx wrangler d1 execute mota-auth \
  --file _migrations/<sequence>_passkey_auth.sql \
  --remote
```

For SQLite, PostgreSQL, or MySQL, set `AUTH_DB_URL` and use the generated Better Auth CLI
configuration:

```bash
npx @better-auth/cli@latest migrate \
  --config src/lib/modules/auth/passkey/auth-cli.ts
```

The schema includes Better Auth's `user`, `session`, `account`, and `verification` models,
the Passkey `passkey` model, plus CorePass `corepass_profile` and `restore_challenge`.

## Routes and flows

### Login

Opening the configured login page presents an explicit sign-in button. Clicking it calls
`signIn.passkey()` within a user gesture so the browser's WebAuthn chooser can open reliably.
The button permits retry after cancellation or failure. MOTA navbar
items with `action: "signin"` invoke the same flow without visiting the page.

### Registration

The registration page:

1. signs in with Better Auth's anonymous plugin;
2. creates a browser passkey;
3. waits for signed CorePass enrichment when `finalize` is `after`.

The email field is hidden by default. Set `requestRegistrationEmail: true` to show it as
optional. It is also shown and becomes mandatory when `requireRegistrationEmail` is enabled.
`requireEmail` instead requires the email to come from the signed CorePass payload.

### Recovery

Recovery is available when `finalize: "after"`. The page creates a short-lived challenge,
shows a QR code and a `corepass://passkey-restore` link, polls for CorePass verification,
then registers the replacement passkey. Existing CorePass profile data is retained.

CorePass calls these root routes:

- `HEAD` / `POST /webauthn/data`
- `POST /webauthn/restore/init`
- `POST /webauthn/restore`
- `POST /webauthn/restore/complete`

They intentionally do not live below the configurable Better Auth API path.

## Configuration

The installer pre-fills secure, usable defaults:

```ts
modules: {
  auth: {
    enabled: true,
    strategy: ['passkey'],
    primaryStrategy: 'passkey',
    passkey: {
      database: 'd1',
      route: '/auth',
      paths: { login: '/login', register: '/register', recover: '/recover' },
      rpName: 'MOTA',
      authenticatorAttachment: 'platform',
      residentKey: 'preferred',
      userVerification: 'preferred',
      finalize: 'after',
      requestRegistrationEmail: false,
      requireRegistrationEmail: false,
      requireEmail: false,
      requireO18y: false,
      requireO21y: false,
      requireKyc: false,
      allowOnlyBackedUp: false,
      allowNetwork: ['mainnet', 'enterprise'],
      sessionMaxAge: 604800,
      timestampWindowMs: 600000,
      deleteAccountWithoutPasskeyAfterMs: 300000,
      restoreChallengeExpiryMs: 300000,
      signaturePath: '/webauthn/data',
      restoreSignaturePath: '/webauthn/restore'
    }
  }
}
```

`rpId` defaults to the hostname of `siteConfig.url`. An explicit RP ID must be the current
hostname or a registrable parent domain. Changing an RP ID makes previously created
credentials unavailable on the new relying party.

## Uninstall

```bash
npx addon bchainhub/mota-addon-passkey passkey uninstall
```

The uninstaller:

- reads `.mota-addons/passkey.json` so custom route paths are removed correctly;
- removes the passkey module and all three pages;
- removes `modules.auth` from MOTA config;
- removes the logged-in logout navbar item added by the installer;
- removes installed libraries and selected database driver;
- removes the addon's migration files.

It explicitly asks whether to delete authentication data and database structures. The
default is **keep**. Choosing **delete** is destructive and removes all Better Auth users,
sessions, accounts, passkeys, CorePass profiles, and recovery challenges. Set `AUTH_DB_URL`
before cleanup for non-D1 databases. Back up production data first.

If other application features also use any installed library, reinstall that shared library
after the addon uninstall.

## Security notes

- Keep `finalize: "after"` when CorePass enrichment or recovery is required.
- Production origins and RP IDs must be stable and use HTTPS.
- Restrict `trustedOrigins` if the application accepts requests from additional origins.
- Review age/KYC/backup policy switches before enabling them: failed signed enrichment can
  remove the incomplete account by design.
- Never commit secrets or production database URLs.

## References

- [Better Auth Passkey documentation](https://better-auth.com/docs/plugins/passkey)
- [CorePass Better Auth plugin](https://github.com/CorePass/better-auth-corepass-passkey)
- [MOTA starter addon documentation](https://github.com/bchainhub/dapp-starter)

## License

Licensed under the [CORE License](LICENSE).
