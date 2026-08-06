---
to: src/routes/[[lang]]<%= loginPath %>/+page.svelte
---
<script lang="ts">
	import { onMount } from 'svelte';
	import { startLoginFlow } from '$modules/auth/passkey/client';

	let state: 'ready' | 'working' | 'error' = 'ready';
	let message = '';

	async function login() {
		state = 'working';
		message = '';
		try {
			await startLoginFlow();
		} catch (error) {
			message = error instanceof Error ? error.message : 'Passkey sign-in failed.';
			state = 'error';
		}
	}

	onMount(login);
</script>

<svelte:head><title>Sign in</title></svelte:head>

<section class="mx-auto max-w-md py-16 px-4">
	<div class="rounded-3xl border border-slate-200 bg-white p-8 text-center shadow-xl dark:border-slate-700 dark:bg-slate-900">
		<h1 class="text-3xl font-bold">Sign in with CorePass</h1>
		<p class="mt-3 text-slate-600 dark:text-slate-300">Use the passkey stored in your browser or CorePass device.</p>
		{#if state === 'working'}<p class="mt-8" role="status">Waiting for your browser…</p>{/if}
		{#if message}<p class="mt-6 text-red-600" role="alert">{message}</p>{/if}
		<button class="mt-8 w-full rounded-xl bg-indigo-600 px-5 py-3 font-semibold text-white hover:bg-indigo-500 disabled:opacity-60" disabled={state === 'working'} on:click={login}>
			{state === 'working' ? 'Signing in…' : 'Try passkey again'}
		</button>
		<a class="mt-5 inline-block text-sm text-indigo-600 hover:underline dark:text-indigo-400" href="<%= recoverPath %>">Lost your passkey?</a>
	</div>
</section>

