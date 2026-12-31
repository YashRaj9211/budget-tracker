import { vi, describe, it, expect, beforeEach } from 'vitest';

// A tiny in-memory database, so these tests cover the stores, the queue and the sync together
const mem = vi.hoisted(() => {
	const storage: Record<string, string> = {};
	globalThis.localStorage = {
		getItem: (k: string) => storage[k] ?? null,
		setItem: (k: string, v: string) => { storage[k] = v; },
		removeItem: (k: string) => { delete storage[k]; },
		clear: () => { Object.keys(storage).forEach((k) => delete storage[k]); },
		key: () => null,
		length: 0,
	};
	// eslint-disable-next-line @typescript-eslint/no-explicit-any
	const table = () => new Map<string, any>();
	return { tx: table(), splits: table(), groups: table(), queue: table() };
});

vi.mock('../db', () => {
	const all = (t: Map<string, unknown>) => async () => structuredClone([...t.values()]);
	const put = (t: Map<string, unknown>) => async (r: { id: string }) => void t.set(r.id, structuredClone(r));
	const del = (t: Map<string, unknown>) => async (id: string) => void t.delete(id);
	const unsynced = (t: Map<string, { syncStatus?: string; serverId?: string }>) => async () =>
		structuredClone([...t.values()].filter((r) => r.syncStatus !== 'synced' || !r.serverId));
	const mark = (t: Map<string, object>) => async (id: string, serverId: string) => {
		const r = t.get(id);
		if (r) t.set(id, { ...r, syncStatus: 'synced', serverId });
	};
	return {
		getTransaction: async (id: string) => structuredClone(mem.tx.get(id)),
		addTransaction: put(mem.tx), deleteTransaction: del(mem.tx), getAllTransactions: all(mem.tx),
		getTransactionsByMonth: all(mem.tx), getUnsyncedTransactions: unsynced(mem.tx), markTransactionSynced: mark(mem.tx),
		saveSplit: put(mem.splits), deleteSplit: del(mem.splits), getAllSplits: all(mem.splits),
		getUnsyncedSplits: unsynced(mem.splits), markSplitSynced: mark(mem.splits),
		saveGroup: put(mem.groups), deleteGroup: del(mem.groups), getAllGroups: all(mem.groups),
		getUnsyncedGroups: unsynced(mem.groups), markGroupSynced: mark(mem.groups),
		addToSyncQueue: put(mem.queue), updateSyncQueueItem: put(mem.queue), removeSyncQueueItem: del(mem.queue),
		getSyncQueue: all(mem.queue), getSyncQueueCount: async () => mem.queue.size,
		getUnsyncedBudgets: async () => [], getAllBudgets: async () => [], getActiveBudget: async () => undefined,
	};
});

vi.mock('../api/financeHubApi', () => ({
	groupApi: { create: vi.fn(), deleteGroup: vi.fn(), getOverview: vi.fn() },
	expenseApi: { create: vi.fn(), update: vi.fn(), delete: vi.fn(), getChanges: vi.fn(), setShareInBudget: vi.fn() },
	budgetApi: { getAll: vi.fn() },
	categoryApi: { list: vi.fn() },
}));

import { expenseApi, groupApi, budgetApi, categoryApi } from '../api/financeHubApi';
import { ApiError } from '../api/client';
import { useAuthStore } from '../stores/authStore';
import { useSplitStore } from '../stores/splitStore';
import { useTransactionStore } from '../stores/transactionStore';
import { syncService } from './syncService';

type Created = Awaited<ReturnType<typeof expenseApi.create>>;
const setOnline = (value: boolean) => Object.defineProperty(navigator, 'onLine', { value, configurable: true });
const tea = { type: 'expense' as const, amount: 50, description: 'Tea', category: 'Food', account: 'Cash', date: '2026-10-02' };
const dinner = { groupId: 'g1', title: 'Dinner', amount: 100, paidBy: 'You', splitAmong: ['You', 'Rahul'], splitAmongIds: ['u1', 'u2'], date: '2026-10-02' };

const reconnect = async () => {
	setOnline(true);
	await syncService.syncAll({ force: true });
};

/** Makes the next upload hang until `finish` is called. */
const slowUpload = () => {
	let finish!: () => void;
	vi.mocked(expenseApi.create).mockImplementationOnce(() => new Promise((r) => { finish = () => r({ id: 'server-1' } as Created); }));
	return () => finish();
};

beforeEach(() => {
	Object.values(mem).forEach((t) => t.clear());
	vi.resetAllMocks();
	vi.mocked(expenseApi.create).mockResolvedValue({ id: 'server-1' } as Created);
	vi.mocked(expenseApi.getChanges).mockResolvedValue({ ids: [], expenses: [] });
	vi.mocked(groupApi.getOverview).mockResolvedValue({ groups: [], expenses: [] });
	vi.mocked(budgetApi.getAll).mockResolvedValue([]);
	vi.mocked(categoryApi.list).mockResolvedValue([]);
	useAuthStore.setState({ isAuthenticated: true, token: 't', user: { id: 'u1', name: 'Me', email: 'me@example.com', username: 'me' } });
	useSplitStore.setState({ groups: [], splits: [], selectedGroupId: null });
	setOnline(false);
});

describe('deleting something before it was uploaded', () => {
	const onlyTx = () => [...mem.tx.keys()][0];

	it('never uploads a deleted expense', async () => {
		await useTransactionStore.getState().addTransaction(tea);
		await vi.waitFor(() => expect(mem.queue.size).toBe(1));
		await useTransactionStore.getState().deleteTransaction(onlyTx());
		await reconnect();
		expect(expenseApi.create).not.toHaveBeenCalled();
		expect(mem.queue.size).toBe(0);
	});

	it('never uploads a split deleted from the home screen', async () => {
		await useSplitStore.getState().addSplit(dinner);
		await useTransactionStore.getState().deleteTransaction(onlyTx());
		expect(useSplitStore.getState().splits).toHaveLength(0);
		await reconnect();
		expect(expenseApi.create).not.toHaveBeenCalled();
	});

	it('never uploads a split deleted from its group', async () => {
		await useSplitStore.getState().addSplit(dinner);
		await useSplitStore.getState().removeSplit(onlyTx());
		await reconnect();
		expect(expenseApi.create).not.toHaveBeenCalled();
	});

	it('never uploads a deleted group or its expenses', async () => {
		await useSplitStore.getState().addGroup({ name: 'Trip' });
		const groupId = useSplitStore.getState().groups[0].id;
		await useSplitStore.getState().addSplit({ ...dinner, groupId });
		await useSplitStore.getState().removeGroup(groupId);
		await reconnect();
		expect(groupApi.create).not.toHaveBeenCalled();
		expect(groupApi.deleteGroup).not.toHaveBeenCalled();
		expect(expenseApi.create).not.toHaveBeenCalled();
	});

	it('removes it from the server when it was deleted while the queue was uploading it', async () => {
		await useTransactionStore.getState().addTransaction(tea);
		await vi.waitFor(() => expect(mem.queue.size).toBe(1));
		const finish = slowUpload();
		const syncing = reconnect();
		await vi.waitFor(() => expect(expenseApi.create).toHaveBeenCalled());
		await useTransactionStore.getState().deleteTransaction(onlyTx());
		finish();
		await syncing;
		expect(expenseApi.delete).toHaveBeenCalledWith('server-1');
		expect(mem.tx.size).toBe(0);
		expect(mem.queue.size).toBe(0);
	});

	it('removes it from the server when it was deleted right after adding it online', async () => {
		setOnline(true);
		const finish = slowUpload();
		await useTransactionStore.getState().addTransaction(tea);
		await vi.waitFor(() => expect(expenseApi.create).toHaveBeenCalled());
		await useTransactionStore.getState().deleteTransaction(onlyTx());
		finish();
		await vi.waitFor(() => expect(expenseApi.delete).toHaveBeenCalledWith('server-1'));
		expect(mem.tx.size).toBe(0);
	});
});

describe('changes around an upload', () => {
	it('uploads an expense edited offline once, with the edit', async () => {
		await useTransactionStore.getState().addTransaction(tea);
		await vi.waitFor(() => expect(mem.queue.size).toBe(1));
		await useTransactionStore.getState().editTransaction([...mem.tx.keys()][0], { amount: 80 });
		await reconnect();
		expect(expenseApi.create).toHaveBeenCalledTimes(1);
		expect(expenseApi.create).toHaveBeenCalledWith(expect.objectContaining({ amount: 80 }));
	});

	it('does not upload an expense twice when a sync starts while it is being saved', async () => {
		setOnline(true);
		const finish = slowUpload();
		await useTransactionStore.getState().addTransaction(tea);
		await vi.waitFor(() => expect(expenseApi.create).toHaveBeenCalled());
		await syncService.syncAll({ force: true });
		finish();
		await vi.waitFor(() => expect([...mem.tx.values()][0].serverId).toBe('server-1'));
		expect(expenseApi.create).toHaveBeenCalledTimes(1);
	});

	it('still deletes an already uploaded expense on the server', async () => {
		mem.tx.set('a', { ...tea, id: 'a', createdAt: 1, serverId: 'server-7', syncStatus: 'synced' });
		await useTransactionStore.getState().deleteTransaction('a');
		await reconnect();
		expect(expenseApi.delete).toHaveBeenCalledWith('server-7');
	});
});

describe('counting my share of a split in my budget', () => {
	const bill = (over: object = {}) => ({
		id: 'e1', type: 'SPLIT', amount: '200', description: 'Dinner', userId: 'u2', expenseDate: '2026-10-02T00:00:00Z', createdAt: '2026-10-02T00:00:00Z',
		splits: [
			{ userId: 'u1', amount: '100', isPaid: false, includeInBudget: true },
			{ userId: 'u2', amount: '100', isPaid: true, includeInBudget: false },
		],
		...over,
	});
	const download = (expense: object) =>
		vi.mocked(expenseApi.getChanges).mockResolvedValue({ ids: ['e1'], expenses: [expense] } as Awaited<ReturnType<typeof expenseApi.getChanges>>);

	it("reads my own choice, not the payer's", async () => {
		download(bill());
		await reconnect();
		expect(mem.tx.get('e1')).toMatchObject({ amount: 100, paidByMe: false, includeInBudget: true, lentAmount: 0 });
	});

	it('sends a choice made offline once, with the last value', async () => {
		download(bill());
		await reconnect();
		setOnline(false);
		await useTransactionStore.getState().setShareInBudget('e1', false);
		await useTransactionStore.getState().setShareInBudget('e1', true);
		await useTransactionStore.getState().setShareInBudget('e1', false);
		expect(mem.tx.get('e1').includeInBudget).toBe(false);
		await reconnect();
		expect(expenseApi.setShareInBudget).toHaveBeenCalledTimes(1);
		expect(expenseApi.setShareInBudget).toHaveBeenCalledWith('e1', false);
		expect(expenseApi.update).not.toHaveBeenCalled();
		expect(mem.queue.size).toBe(0);
	});

	it('keeps a choice that could not be uploaded yet', async () => {
		mem.tx.set('e1', { ...tea, id: 'e1', serverId: 'e1', createdAt: 1, syncStatus: 'synced', isSplit: true });
		await useTransactionStore.getState().setShareInBudget('e1', false);
		vi.mocked(expenseApi.setShareInBudget).mockRejectedValue(new Error('refused'));
		download(bill());
		await reconnect();
		expect(mem.tx.get('e1').includeInBudget).toBe(false);
	});

	it('forgets the choice when the bill is gone', async () => {
		mem.tx.set('e1', { ...tea, id: 'e1', serverId: 'e1', createdAt: 1, syncStatus: 'synced', isSplit: true });
		await useTransactionStore.getState().setShareInBudget('e1', false);
		vi.mocked(expenseApi.setShareInBudget).mockRejectedValue(new ApiError('Not found', 404));
		await reconnect();
		expect(mem.queue.size).toBe(0);
	});

	it('uploads a split made offline before the choice about it', async () => {
		await useSplitStore.getState().addSplit(dinner);
		const id = [...mem.tx.keys()][0];
		await useTransactionStore.getState().setShareInBudget(id, false);
		await reconnect();
		expect(vi.mocked(expenseApi.create).mock.invocationCallOrder[0])
			.toBeLessThan(vi.mocked(expenseApi.setShareInBudget).mock.invocationCallOrder[0]);
		expect(expenseApi.setShareInBudget).toHaveBeenCalledWith(id, false);
	});

	it('shows only what is still lent', async () => {
		const shares = (paid: boolean) => [
			{ userId: 'u1', amount: '100', isPaid: true },
			{ userId: 'u2', amount: '100', isPaid: paid },
		];
		download(bill({ userId: 'u1', splits: shares(false) }));
		await reconnect();
		expect(mem.tx.get('e1')).toMatchObject({ amount: 100, lentAmount: 100 });
		download(bill({ userId: 'u1', splits: shares(true) }));
		await reconnect();
		expect(mem.tx.get('e1')).toMatchObject({ amount: 100, lentAmount: 0 });
	});
});
