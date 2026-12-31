/// <reference lib="webworker" />
import { cleanupOutdatedCaches, createHandlerBoundToURL, precacheAndRoute } from 'workbox-precaching';
import { NavigationRoute, registerRoute } from 'workbox-routing';
import { CacheFirst } from 'workbox-strategies';
import { ExpirationPlugin } from 'workbox-expiration';
import { CacheableResponsePlugin } from 'workbox-cacheable-response';
import { clientsClaim } from 'workbox-core';

declare const self: ServiceWorkerGlobalScope;

// ---- Offline caching (same behaviour the generated worker had) -------------
precacheAndRoute(self.__WB_MANIFEST);
cleanupOutdatedCaches();
registerRoute(new NavigationRoute(createHandlerBoundToURL('index.html')));

const YEAR = 60 * 60 * 24 * 365;
registerRoute(
	({ url }) => url.origin === 'https://fonts.googleapis.com',
	new CacheFirst({
		cacheName: 'google-fonts-cache',
		plugins: [
			new ExpirationPlugin({ maxEntries: 10, maxAgeSeconds: YEAR }),
			new CacheableResponsePlugin({ statuses: [0, 200] }),
		],
	}),
);
registerRoute(
	({ url }) => url.origin === 'https://fonts.gstatic.com',
	new CacheFirst({
		cacheName: 'gstatic-fonts-cache',
		plugins: [
			new ExpirationPlugin({ maxEntries: 10, maxAgeSeconds: YEAR }),
			new CacheableResponsePlugin({ statuses: [0, 200] }),
		],
	}),
);

// registerType 'autoUpdate': take over as soon as a new worker installs.
self.skipWaiting();
clientsClaim();

// ---- Web Push --------------------------------------------------------------
interface PushData {
	title?: string;
	body?: string;
	url?: string;
	tag?: string;
	type?: string;
}

self.addEventListener('push', (event) => {
	let data: PushData;
	try {
		data = event.data ? (event.data.json() as PushData) : {};
	} catch {
		data = { body: event.data?.text() };
	}
	// Always show something: browsers (iOS especially) revoke the subscription of
	// sites that receive a push without displaying a notification.
	event.waitUntil(
		self.registration.showNotification(data.title || 'Dekh Kar', {
			body: data.body || '',
			icon: '/budget-tracker-icon.png',
			badge: '/budget-tracker-icon.png',
			tag: data.tag,
			data: { url: data.url || '/', type: data.type },
		}),
	);
});

self.addEventListener('notificationclick', (event) => {
	event.notification.close();
	const target = new URL((event.notification.data?.url as string) || '/', self.location.origin).href;

	event.waitUntil(
		(async () => {
			const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
			for (const client of windows) {
				if (new URL(client.url).origin === self.location.origin) {
					await client.focus();
					// Tell the open app to route; fall back to navigate if it ignores us.
					client.postMessage({ type: 'PUSH_NAVIGATE', url: target });
					return;
				}
			}
			await self.clients.openWindow(target);
		})(),
	);
});
