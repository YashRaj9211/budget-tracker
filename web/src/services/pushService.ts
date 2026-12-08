import { getVapidPublicKeyApi, subscribePushApi, unsubscribePushApi } from '../api/pushApi';
import { getDevicePlatform, isPWAInstalled } from '../utils/pwa';

export type PushSupport =
	| 'supported'
	| 'unsupported' // browser has no Push API
	| 'needs-install'; // iOS only delivers push to a PWA added to the Home Screen

export type PushPermission = NotificationPermission | 'unsupported';

export function getPushSupport(): PushSupport {
	if (typeof window === 'undefined') return 'unsupported';
	if (getDevicePlatform() === 'ios' && !isPWAInstalled()) return 'needs-install';
	const ok = 'serviceWorker' in navigator && 'PushManager' in window && 'Notification' in window;
	return ok ? 'supported' : 'unsupported';
}

export function getPermission(): PushPermission {
	return typeof Notification === 'undefined' ? 'unsupported' : Notification.permission;
}

/** Web Push wants the VAPID key as bytes, but the server sends it base64url. */
function urlBase64ToUint8Array(base64: string): Uint8Array<ArrayBuffer> {
	const padded = (base64 + '='.repeat((4 - (base64.length % 4)) % 4)).replace(/-/g, '+').replace(/_/g, '/');
	const raw = atob(padded);
	const out = new Uint8Array(new ArrayBuffer(raw.length));
	for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i);
	return out;
}

async function getRegistration(): Promise<ServiceWorkerRegistration> {
	return navigator.serviceWorker.ready;
}

export async function getCurrentSubscription(): Promise<PushSubscription | null> {
	if (getPushSupport() !== 'supported') return null;
	const reg = await getRegistration();
	return reg.pushManager.getSubscription();
}

/**
 * Asks for permission (must be called from a user gesture such as a tap), subscribes
 * this device and registers it with the backend. Returns the resulting permission.
 */
export async function enablePush(): Promise<PushPermission> {
	if (getPushSupport() !== 'supported') return getPermission();

	const permission = await Notification.requestPermission();
	if (permission !== 'granted') return permission;

	await syncSubscription();
	return permission;
}

/**
 * Makes sure this device has a live subscription registered for the signed-in user.
 * Safe to call on every login/app start: it never prompts, and does nothing unless the
 * user has already granted permission. Endpoints can change, so we always re-send it.
 */
export async function syncSubscription(): Promise<boolean> {
	if (getPushSupport() !== 'supported' || getPermission() !== 'granted') return false;
	const reg = await getRegistration();
	let sub = await reg.pushManager.getSubscription();
	if (!sub) {
		const key = await getVapidPublicKeyApi();
		sub = await reg.pushManager.subscribe({
			userVisibleOnly: true,
			applicationServerKey: urlBase64ToUint8Array(key),
		});
	}
	await subscribePushApi(sub.toJSON());
	return true;
}

/** Removes this device from the server and the browser. `token` is needed during logout. */
export async function disablePush(token?: string): Promise<void> {
	const sub = await getCurrentSubscription();
	if (!sub) return;
	try {
		await unsubscribePushApi(sub.endpoint, token);
	} finally {
		await sub.unsubscribe();
	}
}

/** The service worker asks the open app to route when a notification is tapped. */
export function listenForPushNavigation(navigate: (path: string) => void): () => void {
	if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return () => {};
	const handler = (event: MessageEvent) => {
		if (event.data?.type !== 'PUSH_NAVIGATE') return;
		const url = new URL(event.data.url as string, window.location.origin);
		navigate(url.pathname + url.search + url.hash);
	};
	navigator.serviceWorker.addEventListener('message', handler);
	return () => navigator.serviceWorker.removeEventListener('message', handler);
}
