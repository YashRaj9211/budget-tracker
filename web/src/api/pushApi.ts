import apiClient from './client';

export async function getVapidPublicKeyApi(): Promise<string> {
	const res = await apiClient.get<{ publicKey: string }>('/api/_private/v1/push/vapid-public-key');
	return res.data.publicKey;
}

export async function subscribePushApi(subscription: PushSubscriptionJSON): Promise<void> {
	await apiClient.post('/api/_private/v1/push/subscribe', subscription);
}

/** Pass `token` when calling during logout, after the stored token has been cleared. */
export async function unsubscribePushApi(endpoint: string, token?: string): Promise<void> {
	await apiClient.delete('/api/_private/v1/push/subscribe', {
		data: { endpoint },
		headers: token ? { Authorization: `Bearer ${token}`, 'x-token': token } : undefined,
	});
}
