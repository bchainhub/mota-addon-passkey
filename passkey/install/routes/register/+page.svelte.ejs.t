---
to: src/routes/[[lang]]<%= registerPath %>/+page.svelte
---
<script lang="ts">
	import { startRegistrationFlow } from '$modules/auth/passkey/client';
	import { getPasskeyConfig } from '$modules/auth/passkey/shared';

	const config = getPasskeyConfig();
	const requestEmail = config.requestRegistrationEmail === true || config.requireRegistrationEmail === true;
	let email = '';
	let working = false;
	let waiting = false;
	let message = '';

	async function register() {
		working = true;
		message = '';
		try {
			waiting = await startRegistrationFlow({ email: email || undefined });
		} catch (error) {
			message = error instanceof Error ? error.message : 'Registration failed.';
		} finally {
			working = false;
		}
	}
</script>

<svelte:head><title>Register</title></svelte:head>

<section class="mx-auto max-w-md py-16 px-4">
	<div class="rounded-3xl border border-slate-200 bg-white p-8 shadow-xl dark:border-slate-700 dark:bg-slate-900">
		<h1 class="text-center text-3xl font-bold">Register with CorePass</h1>
		<p class="mt-3 text-center text-slate-600 dark:text-slate-300">Create an anonymous account, add a passkey, and let CorePass verify your profile.</p>
		{#if waiting}
			<div class="mt-8 rounded-xl bg-indigo-50 p-5 text-indigo-900 dark:bg-indigo-950 dark:text-indigo-100" role="status">
				Passkey created. Complete the request in CorePass; this page will remain available while your profile is enriched.
			</div>
		{:else}
			{#if requestEmail}
				<label class="mt-8 block text-sm font-medium" for="email">Email{config.requireRegistrationEmail ? '' : ' (optional)'}</label>
				<input id="email" type="email" autocomplete="email" required={config.requireRegistrationEmail === true} bind:value={email} class="mt-2 w-full rounded-xl border border-slate-300 bg-transparent px-4 py-3 dark:border-slate-600" />
			{/if}
			{#if message}<p class="mt-4 text-red-600" role="alert">{message}</p>{/if}
			<button class="mt-6 w-full rounded-xl bg-indigo-600 px-5 py-3 font-semibold text-white hover:bg-indigo-500 disabled:opacity-60" disabled={working} on:click={register}>
				{working ? 'Opening passkey…' : 'Create account'}
			</button>
		{/if}
		<a class="mt-5 block text-center text-sm text-indigo-600 hover:underline dark:text-indigo-400" href="<%= loginPath %>">Already registered? Sign in</a>
	</div>
</section>
