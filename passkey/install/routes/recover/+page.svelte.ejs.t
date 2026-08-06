---
to: src/routes/[[lang]]<%= recoverPath %>/+page.svelte
---
<script lang="ts">
	import { onDestroy, onMount } from 'svelte';
	import { initRecovery } from '$modules/auth/passkey/client';

	type Phase = 'loading' | 'waiting' | 'registering' | 'complete' | 'expired' | 'error';
	let phase: Phase = 'loading';
	let qr = '';
	let deepLink = '';
	let message = '';
	let expiresAt = 0;
	let timer: ReturnType<typeof setInterval> | undefined;
	let stopped = false;

	async function start() {
		phase = 'loading';
		message = '';
		try {
			const recovery = await initRecovery();
			expiresAt = recovery.expiresAt;
			deepLink = recovery.deepLink;
			qr = await (await import('qrcode')).default.toDataURL(deepLink, { width: 280, margin: 2 });
			phase = 'waiting';
			timer = setInterval(async () => {
				if (stopped || phase !== 'waiting') return;
				if (Date.now() >= expiresAt * 1000) {
					phase = 'expired';
					return;
				}
				try {
					const result = await recovery.poll();
					if (!result.ok || result.status !== 'completed') return;
					phase = 'registering';
					await recovery.registerPasskey();
					phase = 'complete';
					setTimeout(() => window.location.assign('<%= successPath %>'), 1200);
				} catch (error) {
					const text = error instanceof Error ? error.message : '';
					if (/expired/i.test(text)) phase = 'expired';
				}
			}, 2500);
		} catch (error) {
			message = error instanceof Error ? error.message : 'Recovery could not be started.';
			phase = 'error';
		}
	}

	onMount(start);
	onDestroy(() => {
		stopped = true;
		if (timer) clearInterval(timer);
	});
</script>

<svelte:head><title>Recover passkey</title></svelte:head>

<section class="mx-auto max-w-lg py-16 px-4">
	<div class="rounded-3xl border border-slate-200 bg-white p-8 text-center shadow-xl dark:border-slate-700 dark:bg-slate-900">
		<h1 class="text-3xl font-bold">Recover your passkey</h1>
		<p class="mt-3 text-slate-600 dark:text-slate-300">Prove account ownership in CorePass, then register a new browser passkey.</p>
		{#if phase === 'loading'}<p class="mt-8" role="status">Preparing secure recovery…</p>{/if}
		{#if phase === 'waiting'}
			<img class="mx-auto mt-8 rounded-xl" src={qr} alt="CorePass recovery QR code" width="280" height="280" />
			<a class="mt-5 inline-block rounded-xl bg-indigo-600 px-5 py-3 font-semibold text-white hover:bg-indigo-500" href={deepLink}>Open CorePass</a>
			<p class="mt-5 text-sm text-slate-500">Scan the code on another device or open CorePass on this device. Keep this page open.</p>
		{/if}
		{#if phase === 'registering'}<p class="mt-8" role="status">Identity verified. Registering the replacement passkey…</p>{/if}
		{#if phase === 'complete'}<p class="mt-8 text-emerald-600" role="status">Recovery complete. Redirecting…</p>{/if}
		{#if phase === 'expired' || phase === 'error'}
			<p class="mt-8 text-red-600" role="alert">{message || 'The recovery request expired.'}</p>
			<button class="mt-5 rounded-xl bg-indigo-600 px-5 py-3 font-semibold text-white hover:bg-indigo-500" on:click={start}>Start again</button>
		{/if}
		<a class="mt-6 block text-sm text-indigo-600 hover:underline dark:text-indigo-400" href="<%= loginPath %>">Return to sign in</a>
	</div>
</section>

