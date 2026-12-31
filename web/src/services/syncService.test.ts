import { vi } from 'vitest';

vi.hoisted(() => {
	const storage: Record<string, string> = {};
	globalThis.localStorage = {
		getItem: (k: string) => storage[k] ?? null,
		setItem: (k: string, v: string) => { storage[k] = v; },
		removeItem: (k: string) => { delete storage[k]; },
		clear: () => { Object.keys(storage).forEach((k) => delete storage[k]); },
		key: (i: number) => Object.keys(storage)[i] ?? null,
		length: 0,
	};
});

import { describe, it, expect, beforeEach } from 'vitest';
import { syncService, useSyncStore } from './syncService';
import * as db from '../db';
import { groupApi, expenseApi, budgetApi } from '../api/financeHubApi';
import { useAuthStore } from '../stores/authStore';
import { ApiError } from '../api/client';

vi.mock('../db', () => ({
	addToSyncQueue: vi.fn().mockResolvedValue(undefined),
	getSyncQueue: vi.fn().mockResolvedValue([]),
	removeSyncQueueItem: vi.fn().mockResolvedValue(undefined),
	updateSyncQueueItem: vi.fn().mockResolvedValue(undefined),
	clearSyncQueue: vi.fn().mockResolvedValue(undefined),
	getSyncQueueCount: vi.fn().mockResolvedValue(0),
	getUnsyncedTransactions: vi.fn().mockResolvedValue([]),
	markTransactionSynced: vi.fn().mockResolvedValue(undefined),
	getUnsyncedGroups: vi.fn().mockResolvedValue([]),
	markGroupSynced: vi.fn().mockResolvedValue(undefined),
	getUnsyncedSplits: vi.fn().mockResolvedValue([]),
	markSplitSynced: vi.fn().mockResolvedValue(undefined),
	getUnsyncedBudgets: vi.fn().mockResolvedValue([]),
	markBudgetSynced: vi.fn().mockResolvedValue(undefined),
	getAllTransactions: vi.fn().mockResolvedValue([]),
	getTransactionsByMonth: vi.fn().mockResolvedValue([]),
	getAllGroups: vi.fn().mockResolvedValue([]),
	getAllSplits: vi.fn().mockResolvedValue([]),
	addTransaction: vi.fn().mockResolvedValue(undefined),
	deleteTransaction: vi.fn().mockResolvedValue(undefined),
	deleteSplit: vi.fn().mockResolvedValue(undefined),
	saveBudget: vi.fn().mockResolvedValue(undefined),
	deleteBudget: vi.fn().mockResolvedValue(undefined),
	clearUserData: vi.fn().mockResolvedValue(undefined),
	getAllBudgets: vi.fn().mockResolvedValue([]),
	getActiveBudget: vi.fn().mockResolvedValue(undefined),
}));

vi.mock('../api/financeHubApi', () => ({
	groupApi: {
		create: vi.fn(),
		deleteGroup: vi.fn(),
		getOverview: vi.fn().mockResolvedValue({ groups: [], expenses: [] }),
	},
	expenseApi: {
		create: vi.fn(),
		update: vi.fn().mockResolvedValue({ id: 'updated' }),
		setCategory: vi.fn().mockResolvedValue(undefined),
		delete: vi.fn(),
		getChanges: vi.fn().mockResolvedValue({ ids: [], expenses: [] }),
	},
	budgetApi: {
		create: vi.fn().mockResolvedValue({ id: 'server-budget-1', amount: 5000, startDate: '2026-10-01', endDate: '2026-10-31' }),
		getAll: vi.fn().mockResolvedValue([]),
		update: vi.fn().mockResolvedValue({ id: 'server-budget-1' }),
		delete: vi.fn().mockResolvedValue({ message: 'Budget deleted' }),
	},
	categoryApi: {
		list: vi.fn().mockResolvedValue([
			{ id: 'cat-1', name: 'Food' },
			{ id: 'cat-2', name: 'Travel' },
		]),
	},
}));

describe('syncService', () => {
	beforeEach(() => {
		vi.clearAllMocks();
		useSyncStore.setState({
			isOnline: true,
			isSyncing: false,
			pendingCount: 0,
			lastSyncTime: null,
			lastError: null,
		});
		useAuthStore.setState({
			isAuthenticated: false,
			user: null,
			token: null,
		});
	});

	it('initializes and sets event listeners without throwing', () => {
		expect(() => syncService.init()).not.toThrow();
	});

	it('enqueues an item and updates pending count', async () => {
		vi.mocked(db.getSyncQueueCount).mockResolvedValueOnce(1);
		vi.mocked(db.getUnsyncedTransactions).mockResolvedValueOnce([]);

		await syncService.enqueue({
			entityType: 'transaction',
			action: 'create',
			recordId: 'tx-123',
			payload: { amount: 500, description: 'Groceries' },
		});

		expect(db.addToSyncQueue).toHaveBeenCalledWith(
			expect.objectContaining({
				entityType: 'transaction',
				action: 'create',
				recordId: 'tx-123',
			})
		);
		expect(useSyncStore.getState().pendingCount).toBe(1);
	});

	it('does not sync when user is not authenticated', async () => {
		const res = await syncService.syncAll();
		expect(res.syncedCount).toBe(0);
		expect(groupApi.create).not.toHaveBeenCalled();
		expect(expenseApi.create).not.toHaveBeenCalled();
	});

	it('does not sync when navigator is offline', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'User 1', email: 'u1@example.com', username: 'u1' },
			token: 'test-token',
		});
		Object.defineProperty(navigator, 'onLine', { value: false, configurable: true });

		const res = await syncService.syncAll();
		expect(res.syncedCount).toBe(0);
		expect(groupApi.create).not.toHaveBeenCalled();

		// restore
		Object.defineProperty(navigator, 'onLine', { value: true, configurable: true });
	});

	it('syncs queued groups, splits, and transactions when authenticated and online', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'User 1', email: 'u1@example.com', username: 'u1' },
			token: 'test-token',
		});

		// Queue contains 1 group, 1 split, 1 transaction
		vi.mocked(db.getSyncQueue).mockResolvedValueOnce([
			{
				id: 'q-1',
				entityType: 'group',
				action: 'create',
				recordId: 'local-group-1',
				payload: { name: 'Weekend Trip', description: 'Fun' },
				createdAt: 1000,
				attempts: 0,
			},
			{
				id: 'q-2',
				entityType: 'split',
				action: 'create',
				recordId: 'local-split-1',
				payload: {
					groupId: 'local-group-1',
					amount: 1200,
					description: 'Dinner',
					splits: [{ userId: 'u1', amount: '1200' }],
				},
				createdAt: 2000,
				attempts: 0,
			},
			{
				id: 'q-3',
				entityType: 'transaction',
				action: 'create',
				recordId: 'local-tx-1',
				payload: {
					type: 'expense',
					amount: 250,
					description: 'Coffee',
					category: 'Food',
					date: '2026-10-02',
				},
				createdAt: 3000,
				attempts: 0,
			},
		]);

		vi.mocked(groupApi.create).mockResolvedValueOnce({
			id: 'server-group-999',
			name: 'Weekend Trip',
			simplifyDebts: false,
			createdAt: new Date().toISOString(),
			updatedAt: new Date().toISOString(),
		});

		vi.mocked(expenseApi.create).mockResolvedValueOnce({
			id: 'server-expense-split-1',
			amount: '1200',
			currency: 'INR',
			description: 'Dinner',
			type: 'SPLIT',
			expenseDate: new Date().toISOString(),
			userId: 'u1',
			createdAt: new Date().toISOString(),
			updatedAt: new Date().toISOString(),
		});

		vi.mocked(expenseApi.create).mockResolvedValueOnce({
			id: 'server-expense-tx-1',
			amount: '250',
			currency: 'INR',
			description: 'Coffee',
			type: 'PERSONAL',
			expenseDate: new Date().toISOString(),
			userId: 'u1',
			createdAt: new Date().toISOString(),
			updatedAt: new Date().toISOString(),
		});

		const res = await syncService.syncAll();
		expect(res.syncedCount).toBe(3);
		expect(res.errors).toEqual([]);

		// Group created & mapped
		expect(groupApi.create).toHaveBeenCalledWith(
			expect.objectContaining({ name: 'Weekend Trip' })
		);
		expect(db.markGroupSynced).toHaveBeenCalledWith('local-group-1', 'server-group-999');

		// Split created with mapped server groupId
		expect(expenseApi.create).toHaveBeenCalledWith(
			expect.objectContaining({
				groupId: 'server-group-999',
				description: 'Dinner',
			})
		);
		expect(db.markSplitSynced).toHaveBeenCalledWith('local-split-1', 'server-expense-split-1');

		// Transaction created with mapped category ID
		expect(expenseApi.create).toHaveBeenCalledWith(
			expect.objectContaining({
				type: 'PERSONAL',
				amount: 250,
				categoryId: 'cat-1',
			})
		);
		expect(db.markTransactionSynced).toHaveBeenCalledWith('local-tx-1', 'server-expense-tx-1');

		// Items removed from queue
		expect(db.removeSyncQueueItem).toHaveBeenCalledWith('q-1');
		expect(db.removeSyncQueueItem).toHaveBeenCalledWith('q-2');
		expect(db.removeSyncQueueItem).toHaveBeenCalledWith('q-3');
	});

	it('syncs queued budgets when authenticated and online', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'User 1', email: 'u1@example.com', username: 'u1' },
			token: 'test-token',
		});

		vi.mocked(db.getSyncQueue).mockResolvedValueOnce([
			{
				id: 'q-budget-1',
				entityType: 'budget',
				action: 'create',
				recordId: 'local-budget-1',
				payload: {
					id: 'local-budget-1',
					totalLimit: 15000,
					startDate: '2026-10-01',
					endDate: '2026-10-31',
					alertThreshold: 85,
				},
				createdAt: 5000,
				attempts: 0,
			},
		]);

		const res = await syncService.syncAll();
		expect(res.syncedCount).toBe(1);
		expect(budgetApi.create).toHaveBeenCalledWith(
			expect.objectContaining({
				id: 'local-budget-1',
				amount: 15000,
				startDate: '2026-10-01',
				endDate: '2026-10-31',
				alertThreshold: 85,
			})
		);
		expect(db.markBudgetSynced).toHaveBeenCalledWith('local-budget-1', 'server-budget-1');
		expect(db.removeSyncQueueItem).toHaveBeenCalledWith('q-budget-1');
	});

	it('prunes locally cached transactions that were deleted remotely on another device', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'User 1', email: 'u1@example.com', username: 'u1' },
			token: 'test-token',
		});

		// Local IndexedDB has 2 transactions:
		// 1. tx-active (exists on server)
		// 2. tx-deleted (deleted on another device, no longer in server expenses)
		// 3. tx-offline-pending (created offline locally, not yet synced)
		vi.mocked(db.getAllTransactions).mockResolvedValue([
			{
				id: 'local-1',
				serverId: 'server-tx-active',
				type: 'expense',
				amount: 100,
				category: 'Food',
				account: 'Default',
				description: 'Lunch',
				date: '2026-10-01',
				createdAt: 1000,
				syncStatus: 'synced',
			},
			{
				id: 'local-2',
				serverId: 'server-tx-deleted-remotely',
				type: 'expense',
				amount: 500,
				category: 'Shopping',
				account: 'Default',
				description: 'Shoes',
				date: '2026-10-02',
				createdAt: 2000,
				syncStatus: 'synced',
			},
			{
				id: 'local-3',
				type: 'expense',
				amount: 50,
				category: 'Snack',
				account: 'Default',
				description: 'Tea',
				date: '2026-10-03',
				createdAt: 3000,
				syncStatus: 'pending',
			},
		]);

		// Server only returns server-tx-active (server-tx-deleted-remotely was deleted!)
		vi.mocked(expenseApi.getChanges).mockResolvedValueOnce({
			ids: ['server-tx-active'],
			expenses: [
			{
				id: 'server-tx-active',
				amount: '100',
				currency: 'INR',
				description: 'Lunch',
				type: 'PERSONAL',
				expenseDate: '2026-10-01T00:00:00.000Z',
				userId: 'u1',
				createdAt: '2026-10-01T00:00:00.000Z',
				updatedAt: '2026-10-01T00:00:00.000Z',
			},
		],
		});

		const res = await syncService.syncAll();
		expect(res.errors).toEqual([]);

		// Verify that the remotely deleted transaction was purged from local IndexedDB
		expect(db.deleteTransaction).toHaveBeenCalledWith('local-2');
		// The active one is retained/updated
		expect(db.deleteTransaction).not.toHaveBeenCalledWith('local-1');
		// The offline pending one is not purged
		expect(db.deleteTransaction).not.toHaveBeenCalledWith('local-3');
	});
	it('keeps an unchanged record that is still listed in a partial download', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'Test', email: 'a@b.c' } as never,
			token: 't',
		});
		vi.mocked(db.getAllTransactions).mockResolvedValue([
			{ id: 'local-1', serverId: 'unchanged', syncStatus: 'synced' },
			{ id: 'local-2', serverId: 'gone', syncStatus: 'synced' },
		] as never);
		vi.mocked(expenseApi.getChanges).mockResolvedValueOnce({ cursor: 'c1', ids: ['unchanged'], expenses: [] });

		await syncService.syncAll({ force: true });

		expect(db.deleteTransaction).toHaveBeenCalledWith('local-2');
		expect(db.deleteTransaction).not.toHaveBeenCalledWith('local-1');
		expect(db.addTransaction).not.toHaveBeenCalled();
		vi.mocked(db.getAllTransactions).mockResolvedValue([]);
	});
});

describe('syncing without duplicates', () => {
	const splitPayload = {
		type: 'SPLIT' as const,
		amount: 1000,
		description: 'Dinner',
		userId: 'u1',
		splits: [
			{ userId: 'u1', amount: '700.00', splitType: 'EXACT' as const },
			{ userId: 'u2', amount: '300.00', splitType: 'EXACT' as const },
		],
	};
	const queued = { id: 'q-1', entityType: 'split' as const, action: 'create' as const, recordId: 'local-1', payload: splitPayload, createdAt: 1, attempts: 0 };
	// The home screen's copy of the split: only my share
	const mirror = {
		id: 'local-1', type: 'expense' as const, amount: 700, description: 'Dinner', category: 'Food', account: 'GPay',
		date: '2026-10-02', createdAt: 1, syncStatus: 'pending' as const, isSplit: true,
	};
	const localSplit = {
		id: 'local-1', groupId: 'g1', title: 'Dinner', amount: 1000, paidBy: 'You', paidById: 'u1',
		splitAmong: ['You', 'Rahul'], splitAmongIds: ['u1', 'u2'], splitAmounts: [700, 300],
		date: '2026-10-02', createdAt: 1, syncStatus: 'pending' as const,
	};
	const created = (id: string) => ({ id }) as Awaited<ReturnType<typeof expenseApi.create>>;

	beforeEach(() => {
		vi.clearAllMocks();
		vi.mocked(expenseApi.create).mockReset();
		vi.mocked(db.getSyncQueue).mockReset().mockResolvedValue([]);
		vi.mocked(db.getUnsyncedTransactions).mockReset().mockResolvedValue([]);
		vi.mocked(db.getUnsyncedSplits).mockReset().mockResolvedValue([]);
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'User 1', email: 'u1@example.com', username: 'u1' },
			token: 'test-token',
		});
	});

	it('uploads an offline split once and links the home screen copy to it', async () => {
		vi.mocked(db.getSyncQueue).mockResolvedValueOnce([queued]);
		vi.mocked(db.getUnsyncedTransactions).mockResolvedValue([mirror]);
		vi.mocked(expenseApi.create).mockResolvedValue(created('server-1'));

		await syncService.syncAll({ force: true });

		expect(expenseApi.create).toHaveBeenCalledTimes(1);
		expect(expenseApi.create).toHaveBeenCalledWith(expect.objectContaining({ type: 'SPLIT', amount: 1000 }));
		expect(db.markSplitSynced).toHaveBeenCalledWith('local-1', 'server-1');
		expect(db.markTransactionSynced).toHaveBeenCalledWith('local-1', 'server-1');
	});

	it('leaves a failed upload to the queue instead of sending it a second way', async () => {
		vi.mocked(db.getSyncQueue).mockResolvedValue([{ ...queued }]);
		vi.mocked(db.getUnsyncedSplits).mockResolvedValue([localSplit]);
		vi.mocked(expenseApi.create).mockRejectedValueOnce(new Error('timeout')).mockResolvedValue(created('server-x'));

		await syncService.syncAll({ force: true });

		expect(expenseApi.create).toHaveBeenCalledTimes(1);
		expect(db.markSplitSynced).not.toHaveBeenCalled();
	});

	it('does the same for a personal expense', async () => {
		const tx = { ...mirror, isSplit: undefined };
		vi.mocked(db.getSyncQueue).mockResolvedValue([{ ...queued, entityType: 'transaction', payload: tx }]);
		vi.mocked(db.getUnsyncedTransactions).mockResolvedValue([tx]);
		vi.mocked(expenseApi.create).mockRejectedValueOnce(new Error('timeout')).mockResolvedValue(created('server-x'));

		await syncService.syncAll({ force: true });

		expect(expenseApi.create).toHaveBeenCalledTimes(1);
	});

	it('never creates a second copy of an expense the server already has', async () => {
		vi.mocked(db.getUnsyncedTransactions).mockResolvedValue([{ ...mirror, isSplit: undefined, serverId: 'server-9' }]);

		await syncService.syncAll({ force: true });

		expect(expenseApi.create).not.toHaveBeenCalled();
	});

	it('still rescues a split the queue gave up on, with the real share of each person', async () => {
		vi.mocked(db.getSyncQueue).mockResolvedValue([{ ...queued, attempts: 5 }]);
		vi.mocked(db.getUnsyncedSplits).mockResolvedValue([localSplit]);
		vi.mocked(expenseApi.create).mockResolvedValue(created('server-1'));

		await syncService.syncAll({ force: true });

		expect(expenseApi.create).toHaveBeenCalledTimes(1);
		expect(vi.mocked(expenseApi.create).mock.calls[0][0]).toMatchObject({
			userId: 'u1',
			splits: [{ userId: 'u1', amount: '700.00' }, { userId: 'u2', amount: '300.00' }],
		});
		expect(db.markTransactionSynced).toHaveBeenCalledWith('local-1', 'server-1');
		expect(db.removeSyncQueueItem).toHaveBeenCalledWith('q-1');
	});

	it('sends the id the device gave a record, so a repeated upload is saved once', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'Test', email: 'a@b.c' } as never,
			token: 't',
		});
		vi.mocked(db.getSyncQueue).mockReset().mockResolvedValue([
			{
				id: 'q-1',
				entityType: 'transaction',
				action: 'create',
				recordId: 'local-tx-9',
				payload: { type: 'expense', amount: 10, description: 'Tea', date: '2026-10-02' },
				createdAt: 1,
				attempts: 0,
			},
		] as never);
		vi.mocked(expenseApi.create).mockResolvedValueOnce({ id: 'local-tx-9' } as never);

		await syncService.syncAll({ force: true });

		expect(vi.mocked(expenseApi.create).mock.calls[0][0]).toMatchObject({ id: 'local-tx-9' });
		vi.mocked(db.getSyncQueue).mockReset().mockResolvedValue([]);
	});

	it('does not use up an item\'s attempts when the server is busy, and stops the queue', async () => {
		useAuthStore.setState({
			isAuthenticated: true,
			user: { id: 'u1', name: 'Test', email: 'a@b.c' } as never,
			token: 't',
		});
		const item = (id: string) => ({
			id,
			entityType: 'transaction',
			action: 'create',
			recordId: 'rec-' + id,
			payload: { type: 'expense', amount: 10, description: 'Tea', date: '2026-10-02' },
			createdAt: 1,
			attempts: 0,
		});
		vi.mocked(db.getSyncQueue).mockReset().mockResolvedValue([item('q-1'), item('q-2')] as never);
		vi.mocked(expenseApi.create).mockRejectedValueOnce(new ApiError('Service Unavailable', 503));

		const res = await syncService.syncAll({ force: true });

		expect(expenseApi.create).toHaveBeenCalledTimes(1); // q-2 waits
		expect(db.updateSyncQueueItem).not.toHaveBeenCalled(); // attempts untouched
		expect(res.errors.length).toBeGreaterThan(0);
		vi.mocked(db.getSyncQueue).mockReset().mockResolvedValue([]);
	});
});
