import { beforeEach, describe, expect, it, vi } from 'vitest';

const api = vi.hoisted(() => ({
	getVapidPublicKeyApi: vi.fn(),
	subscribePushApi: vi.fn(),
	unsubscribePushApi: vi.fn(),
}));
vi.mock('../api/pushApi', () => api);

import { disablePush, enablePush, syncSubscription, turnOffPush } from './pushService';

const storage = new Map<string, string>();
let current: ReturnType<typeof makeSub> | null = null;

function makeSub(key: Uint8Array) {
	return {
		endpoint: 'https://push.example/1',
		options: { applicationServerKey: new Uint8Array(key).buffer },
		toJSON: () => ({ endpoint: 'https://push.example/1' }),
		unsubscribe: vi.fn(async () => {
			current = null;
			return true;
		}),
	};
}

const subscribe = vi.fn(async (o: { applicationServerKey: Uint8Array }) => (current = makeSub(o.applicationServerKey)));

describe('push subscription', () => {
	beforeEach(() => {
		storage.clear();
		current = null;
		vi.clearAllMocks();
		api.getVapidPublicKeyApi.mockResolvedValue('AQID'); // bytes 1, 2, 3
		const notification = { permission: 'granted', requestPermission: async () => 'granted' };
		vi.stubGlobal('localStorage', {
			getItem: (k: string) => storage.get(k) ?? null,
			setItem: (k: string, v: string) => void storage.set(k, v),
			removeItem: (k: string) => void storage.delete(k),
		});
		vi.stubGlobal('Notification', notification);
		vi.stubGlobal('navigator', {
			userAgent: 'Chrome',
			serviceWorker: { ready: Promise.resolve({ pushManager: { getSubscription: async () => current, subscribe } }) },
		});
		vi.stubGlobal('window', { navigator, Notification: notification, PushManager: class {} });
	});

	it('keeps a subscription made with the current key', async () => {
		current = makeSub(new Uint8Array([1, 2, 3]));
		expect(await syncSubscription()).toBe(true);
		expect(subscribe).not.toHaveBeenCalled();
		expect(api.subscribePushApi).toHaveBeenCalledOnce();
	});

	it('replaces a subscription made with an old key', async () => {
		const old = makeSub(new Uint8Array([9, 9, 9]));
		current = old;
		await syncSubscription();
		expect(old.unsubscribe).toHaveBeenCalledOnce();
		expect(subscribe).toHaveBeenCalledOnce();
	});

	it('stays off after the user turns it off, until they turn it on again', async () => {
		await enablePush();
		await turnOffPush();
		expect(current).toBeNull();
		expect(await syncSubscription()).toBe(false);
		expect(current).toBeNull();
		await enablePush();
		expect(current).not.toBeNull();
	});

	it('comes back at the next sign-in after a logout', async () => {
		await enablePush();
		await disablePush('token');
		expect(await syncSubscription()).toBe(true);
	});
});
