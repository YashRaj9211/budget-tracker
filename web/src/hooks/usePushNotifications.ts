import { useCallback, useEffect, useState } from 'react';
import { ApiError } from '../api/client';
import {
	enablePush,
	getCurrentSubscription,
	getPermission,
	getPushSupport,
	turnOffPush,
	type PushPermission,
	type PushSupport,
} from '../services/pushService';

export function usePushNotifications() {
	const [support] = useState<PushSupport>(() => getPushSupport());
	const [permission, setPermission] = useState<PushPermission>(() => getPermission());
	const [subscribed, setSubscribed] = useState(false);
	const [busy, setBusy] = useState(false);
	const [error, setError] = useState<string | null>(null);

	useEffect(() => {
		let cancelled = false;
		getCurrentSubscription()
			.then((sub) => !cancelled && setSubscribed(Boolean(sub)))
			.catch(() => {});
		return () => {
			cancelled = true;
		};
	}, []);

	/** Call from a tap handler: browsers only show the permission prompt for user gestures. */
	const enable = useCallback(async () => {
		setBusy(true);
		setError(null);
		try {
			const result = await enablePush();
			setPermission(result);
			setSubscribed(result === 'granted' && Boolean(await getCurrentSubscription()));
		} catch (err) {
			console.error('[push] enable failed', err);
			setError(
				err instanceof ApiError && err.status === 503
					? "The server can't send notifications right now. Please try again later."
					: 'Could not turn on notifications. Please try again.',
			);
		} finally {
			setBusy(false);
		}
	}, []);

	const disable = useCallback(async () => {
		setBusy(true);
		setError(null);
		try {
			await turnOffPush();
			setSubscribed(false);
		} catch (err) {
			console.error('[push] disable failed', err);
			setError('Could not turn off notifications. Please try again.');
		} finally {
			setBusy(false);
		}
	}, []);

	return { support, permission, subscribed, busy, error, enable, disable };
}
