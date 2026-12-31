import { create } from 'zustand';
import * as db from '../db';
import { ApiError, isTransientError } from '../api/client';
import { readSince, saveCursor } from '../utils/syncCursor';
import { syncLabels } from './labelSync';
import { expenseApi, groupApi, categoryApi, budgetApi, type ApiCategory, type ExpenseSplitInput } from '../api/financeHubApi';
import { useAuthStore } from '../stores/authStore';
import type { SyncQueueItem, SyncStatusState, Transaction, Budget } from '../types';
import { matchCategoryToApi, matchBackfillCategory } from '../utils/categoryMatcher';
import { suggestCategoryFromText } from '../utils/indianCategoryIcons';
import { getSharesPaise, openLent } from '../utils/splitShares';
import type { SplitExpense } from '../types/split';

/** After this many failures the queue stops trying an item. */
const MAX_ATTEMPTS = 5;

/**
 * Who paid and who owes what, rebuilt from a split saved on this device.
 * Returns null when someone is only known by name (old guest data).
 */
function payerAndShares(s: SplitExpense, myId: string): { userId: string; splits: ExpenseSplitInput[] } | null {
	const idOf = (name: string, id?: string) => (name === 'You' ? myId : id && id !== name ? id : null);
	const userId = idOf(s.paidBy, s.paidById);
	if (!userId) return null;

	const shares = getSharesPaise(s);
	const splits: ExpenseSplitInput[] = [];
	for (const [i, name] of (s.splitAmong ?? []).entries()) {
		const id = idOf(name, s.splitAmongIds?.[i]);
		if (!id) return null;
		splits.push({
			userId: id,
			amount: (shares[i] / 100).toFixed(2),
			splitType: s.splitAmounts ? 'EXACT' : 'EQUAL',
			isPaid: id === userId,
		});
	}
	return { userId, splits };
}

// ── Zustand Store for Sync State ──

interface SyncStore extends SyncStatusState {
	setOnline: (online: boolean) => void;
	setSyncing: (syncing: boolean) => void;
	setPendingCount: (count: number) => void;
	setLastError: (error: string | null) => void;
	setLastSyncTime: (time: number) => void;
}

export const useSyncStore = create<SyncStore>((set) => ({
	isOnline: typeof navigator !== 'undefined' ? navigator.onLine : true,
	isSyncing: false,
	pendingCount: 0,
	lastSyncTime: null,
	lastError: null,

	setOnline: (isOnline) => set({ isOnline }),
	setSyncing: (isSyncing) => set({ isSyncing }),
	setPendingCount: (pendingCount) => set({ pendingCount }),
	setLastError: (lastError) => set({ lastError }),
	setLastSyncTime: (lastSyncTime) => set({ lastSyncTime }),
}));

// ── Sync Service Implementation ──

class SyncService {
	private isInitialized = false;
	private syncLock = false;
	private nextAllowedSyncTime = 0;
	/** How many syncs in a row have failed. The wait before the next try grows with it. */
	private failureStreak = 0;
	/** Records deleted on this device while a sync may be uploading them. */
	private cancelled = new Set<string>();
	/** Records being uploaded by the store that created them, so a sync must leave them alone. */
	public readonly uploading = new Set<string>();

	/**
	 * Waits before the next automatic try: 15 seconds, doubling up to 4 minutes, and spread at
	 * random so that devices that failed together do not all come back together.
	 */
	private backOff(): void {
		this.failureStreak = Math.min(this.failureStreak + 1, 5);
		const base = 15000 * 2 ** (this.failureStreak - 1);
		this.nextAllowedSyncTime = Date.now() + base * (0.5 + Math.random());
	}

	/** Initialize event listeners for online/offline changes */
	public init(): void {
		if (this.isInitialized) return;
		this.isInitialized = true;

		if (typeof window !== 'undefined') {
			window.addEventListener('online', () => {
				console.log('[SyncService] Device is back ONLINE. Triggering sync...');
				useSyncStore.getState().setOnline(true);
				this.syncAll();
			});

			window.addEventListener('offline', () => {
				console.log('[SyncService] Device is OFFLINE.');
				useSyncStore.getState().setOnline(false);
			});

			// Also trigger sync on visibility change if online
			document.addEventListener('visibilitychange', () => {
				if (document.visibilityState === 'visible' && navigator.onLine) {
					this.syncAll();
				}
			});
		}

		this.refreshPendingCount();
	}

	/**
	 * Transactions to upload as personal expenses. A split also has a copy in this table (my share,
	 * for the home screen), but it reaches the server as the split itself, never on its own.
	 */
	private async getUnsyncedPersonal(): Promise<Transaction[]> {
		return (await db.getUnsyncedTransactions()).filter((t) => !t.isSplit);
	}

	/** Count total pending items in sync queue and unsynced tables */
	public async refreshPendingCount(): Promise<number> {
		try {
			const queueCount = await db.getSyncQueueCount();
			const unsyncedTx = await this.getUnsyncedPersonal();
			const unsyncedBudgets = await db.getUnsyncedBudgets();
			const total = queueCount + unsyncedTx.length + unsyncedBudgets.length;
			useSyncStore.getState().setPendingCount(total);
			return total;
		} catch (err) {
			console.error('[SyncService] Failed to get pending count:', err);
			return 0;
		}
	}

	/** Forget queued creates and edits of a record, e.g. because a newer version replaces them. */
	public async dropQueued(recordId: string): Promise<void> {
		for (const q of await db.getSyncQueue()) {
			if (q.recordId === recordId && q.action !== 'delete') await db.removeSyncQueueItem(q.id);
		}
	}

	/**
	 * Call this first when deleting a record. Whatever is waiting to upload is dropped, and an
	 * upload already on its way is undone on the server when it arrives. Read the record's
	 * serverId only afterwards, so an upload that just finished is not missed.
	 */
	public async cancelUpload(recordId: string): Promise<void> {
		if (this.syncLock) this.cancelled.add(recordId);
		await this.dropQueued(recordId);
		await this.refreshPendingCount();
	}

	/** Remove something from the server that was deleted here while it was uploading. */
	public async undoUpload(entityType: 'group' | 'split' | 'transaction', recordId: string, serverId: string): Promise<void> {
		try {
			if (entityType === 'group') await groupApi.deleteGroup(serverId);
			else await expenseApi.delete(serverId);
		} catch (err) {
			console.warn('[SyncService] Could not undo upload. Enqueuing delete:', err);
			await this.enqueue({ entityType, action: 'delete', recordId, payload: { serverId } });
		}
	}

	/** Add a task to the persistent sync queue */
	public async enqueue(
		item: Omit<SyncQueueItem, 'id' | 'createdAt' | 'attempts'>
	): Promise<void> {
		const queueItem: SyncQueueItem = {
			...item,
			id: crypto.randomUUID(),
			createdAt: Date.now(),
			attempts: 0,
		};

		await db.addToSyncQueue(queueItem);
		await this.refreshPendingCount();

		// If currently online and authenticated, trigger sync immediately in background
		if (navigator.onLine && useAuthStore.getState().isAuthenticated) {
			this.syncAll().catch((err) =>
				console.error('[SyncService] Background sync failed:', err)
			);
		}
	}

	/**
	 * Perform full synchronization of all offline-saved records to the server,
	 * and pull latest server expenses down into local IndexedDB.
	 */
	public async syncAll(options?: { force?: boolean }): Promise<{ syncedCount: number; errors: string[] }> {
		if (this.syncLock) {
			console.log('[SyncService] Sync already in progress. Skipping.');
			return { syncedCount: 0, errors: [] };
		}

		if (!options?.force && Date.now() < this.nextAllowedSyncTime) {
			console.log('[SyncService] Sync cooling down after previous failure. Skipping.');
			return { syncedCount: 0, errors: [] };
		}

		const auth = useAuthStore.getState();
		if (!auth.isAuthenticated || !auth.user) {
			console.log('[SyncService] User is not authenticated. Records stay offline.');
			return { syncedCount: 0, errors: [] };
		}

		if (typeof navigator !== 'undefined' && !navigator.onLine) {
			console.log('[SyncService] Device is offline. Cannot sync.');
			return { syncedCount: 0, errors: [] };
		}

		this.syncLock = true;
		const store = useSyncStore.getState();
		store.setSyncing(true);
		store.setLastError(null);

		let syncedCount = 0;
		const errors: string[] = [];
		const idMap = new Map<string, string>(); // maps local group ID -> server group ID

		try {
			// Fetch categories to map category names to backend category IDs
			let categories: ApiCategory[] = [];
			try {
				categories = await categoryApi.list();
			} catch (catErr) {
				console.warn('[SyncService] Could not fetch server categories:', catErr);
			}

			const categoryByName = new Map<string, string>();
			for (const c of categories) {
				categoryByName.set(c.name.toLowerCase(), c.id);
			}

			// ── STEP 1: Process items in `sync_queue` ──
			const queue = await db.getSyncQueue();
			// Set when the server could not answer. That says nothing about the item, so it
			// keeps its attempts, and the rest of the queue waits too.
			let serverBusy: unknown = null;
			for (const item of queue) {
				try {
					if (item.attempts >= MAX_ATTEMPTS) {
						// Don't loop infinitely on permanently failing items
						continue;
					}
					if (item.action !== 'delete' && this.cancelled.has(item.recordId)) continue;

					// ── Handle Groups ──
					if (item.entityType === 'group') {
						if (item.action === 'create') {
							const res = await groupApi.create({
								id: item.recordId,
								name: item.payload.name,
								description: item.payload.description || '',
								simplifyDebts: !!item.payload.simplifyDebts,
								memberIds: item.payload.memberIds || [],
							});
							idMap.set(item.recordId, res.id);
							await db.markGroupSynced(item.recordId, res.id);
							await db.removeSyncQueueItem(item.id);
							if (this.cancelled.has(item.recordId)) await this.undoUpload('group', item.recordId, res.id);
							syncedCount++;
						} else if (item.action === 'delete') {
							const targetId = item.payload.serverId || item.recordId;
							await groupApi.deleteGroup(targetId);
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						}
					}

					// ── Handle Split Expenses ──
					else if (item.entityType === 'split') {
						if (item.action === 'create') {
							const payload = { ...item.payload, id: item.recordId };
							// If groupId was local, map to newly created server groupId
							if (payload.groupId && idMap.has(payload.groupId)) {
								payload.groupId = idMap.get(payload.groupId);
							}
							const res = await expenseApi.create(payload);
							await db.markSplitSynced(item.recordId, res.id);
							await db.markTransactionSynced(item.recordId, res.id); // its home screen copy
							await db.removeSyncQueueItem(item.id);
							if (this.cancelled.has(item.recordId)) await this.undoUpload('split', item.recordId, res.id);
							syncedCount++;
						} else if (item.action === 'update') {
							// The only change made to a split from here: does my share count in my budget
							try {
								await expenseApi.setShareInBudget(item.payload.serverId || item.recordId, item.payload.includeInBudget);
							} catch (err) {
								// Someone deleted the bill or took me off it: nothing left to choose
								if (!(err instanceof ApiError && err.status === 404)) throw err;
							}
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						} else if (item.action === 'delete') {
							const targetId = item.payload.serverId || item.recordId;
							await expenseApi.delete(targetId);
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						}
					}

					// ── Handle Personal Transactions ──
					else if (item.entityType === 'transaction') {
						if (item.action === 'create') {
							const t: Transaction = item.payload;
							const catId = matchCategoryToApi(t.category, categories) ||
								(t.category ? categoryByName.get(t.category.toLowerCase()) : null);

							const res = await expenseApi.create({
								id: item.recordId,
								type: t.type === 'income' ? 'INCOME' : 'PERSONAL',
								includeInBudget: t.includeInBudget !== false,
								amount: t.amount,
								description: t.description || 'Personal Transaction',
								currency: 'INR',
								expenseDate: t.date
									? new Date(t.date).toISOString()
									: new Date().toISOString(),
								categoryId: catId || null,
							});
							await db.markTransactionSynced(item.recordId, res.id);
							await db.removeSyncQueueItem(item.id);
							if (this.cancelled.has(item.recordId)) await this.undoUpload('transaction', item.recordId, res.id);
							syncedCount++;
						} else if (item.action === 'update') {
							const targetId = item.payload?.serverId || item.recordId;
							if (targetId) {
								const catId = matchCategoryToApi(item.payload?.category, categories) ||
									(item.payload?.category ? categoryByName.get(item.payload.category.toLowerCase()) : null);
								await expenseApi.update(targetId, {
									amount: item.payload?.amount,
									description: item.payload?.description,
									type: item.payload?.type === 'income' ? 'INCOME' : 'PERSONAL',
									includeInBudget: item.payload?.includeInBudget !== false,
									expenseDate: item.payload?.date
										? new Date(item.payload.date).toISOString()
										: new Date().toISOString(),
									categoryId: catId || null,
								});
								await db.markTransactionSynced(item.recordId, targetId);
							}
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						} else if (item.action === 'delete') {
							if (item.payload?.serverId) {
								await expenseApi.delete(item.payload.serverId);
							}
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						}
					}

					// ── Handle Budgets ──
					else if (item.entityType === 'budget') {
						if (item.action === 'create') {
							const b: Budget = item.payload;
							const res = await budgetApi.create({
								id: b.id,
								amount: b.totalLimit,
								startDate: b.startDate,
								endDate: b.endDate,
								alertThreshold: b.alertThreshold,
							});
							await db.markBudgetSynced(item.recordId, res.id);
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						} else if (item.action === 'delete') {
							const targetId = item.payload?.serverId || item.recordId;
							await budgetApi.delete(targetId);
							await db.removeSyncQueueItem(item.id);
							syncedCount++;
						}
					}
				} catch (err: unknown) {
					if (isTransientError(err)) {
						serverBusy = err;
						break;
					}
					console.error(`[SyncService] Failed to sync queue item ${item.id}:`, err);
					const msg = err instanceof Error ? err.message : String(err);
					errors.push(msg);
					item.attempts = (item.attempts || 0) + 1;
					item.lastError = msg;
					// Saving a cancelled item again would bring it back
					if (item.action === 'delete' || !this.cancelled.has(item.recordId)) await db.updateSyncQueueItem(item);
				}
			}

			if (serverBusy) throw serverBusy;

			// ── STEP 2: Process any unsynced local records the queue is not handling ──
			// Anything still waiting in the queue is retried from there. Uploading it here too
			// would create it twice.
			const remainingQueue = await db.getSyncQueue();
			const waiting = new Set(remainingQueue.filter((q) => q.attempts < MAX_ATTEMPTS).map((q) => q.recordId));
			/** The record got through here, so drop the queue item that had given up on it. */
			const clearQueued = async (recordId: string) => {
				for (const q of remainingQueue) {
					if (q.recordId === recordId && q.action === 'create') await db.removeSyncQueueItem(q.id);
				}
			};

			const uploading = new Set(this.uploading); // taken first: one that finishes now is in neither list
			const unsyncedTx = await this.getUnsyncedPersonal();
			for (const t of unsyncedTx) {
				// With a serverId it is an edit that has not gone through, not a new expense
				if (waiting.has(t.id) || uploading.has(t.id) || this.cancelled.has(t.id) || t.serverId) continue;
				try {
					const catId = t.category
						? categoryByName.get(t.category.toLowerCase())
						: null;

					const res = await expenseApi.create({
						id: t.id,
						type: t.type === 'income' ? 'INCOME' : 'PERSONAL',
						includeInBudget: t.includeInBudget !== false,
						amount: t.amount,
						description: t.description || 'Personal Transaction',
						currency: 'INR',
						expenseDate: t.date
							? new Date(t.date).toISOString()
							: new Date().toISOString(),
						categoryId: catId || null,
					});

					await db.markTransactionSynced(t.id, res.id);
					await clearQueued(t.id);
					if (this.cancelled.has(t.id)) await this.undoUpload('transaction', t.id, res.id);
					syncedCount++;
				} catch (err: unknown) {
					if (isTransientError(err)) throw err; // the server is busy: stop and wait
					console.error(`[SyncService] Failed to sync transaction ${t.id}:`, err);
					const msg = err instanceof Error ? err.message : String(err);
					errors.push(msg);
				}
			}

			const unsyncedBudgets = await db.getUnsyncedBudgets();
			for (const b of unsyncedBudgets) {
				if (waiting.has(b.id)) continue;
				try {
					const res = await budgetApi.create({
						id: b.id,
						amount: b.totalLimit,
						startDate: b.startDate,
						endDate: b.endDate,
						alertThreshold: b.alertThreshold,
					});
					await db.markBudgetSynced(b.id, res.id);
					await clearQueued(b.id);
					syncedCount++;
				} catch (err: unknown) {
					if (isTransientError(err)) throw err; // the server is busy: stop and wait
					console.error(`[SyncService] Failed to sync budget ${b.id}:`, err);
					const msg = err instanceof Error ? err.message : String(err);
					errors.push(msg);
				}
			}

			const unsyncedGroups = await db.getUnsyncedGroups();
			for (const g of unsyncedGroups) {
				if (waiting.has(g.id) || this.cancelled.has(g.id)) continue;
				try {
					const res = await groupApi.create({
						id: g.id,
						name: g.name,
						description: g.description || '',
						simplifyDebts: !!g.simplifyDebts,
						memberIds: [],
					});
					idMap.set(g.id, res.id);
					await db.markGroupSynced(g.id, res.id);
					await clearQueued(g.id);
					if (this.cancelled.has(g.id)) await this.undoUpload('group', g.id, res.id);
					syncedCount++;
				} catch (err: unknown) {
					if (isTransientError(err)) throw err; // the server is busy: stop and wait
					console.error(`[SyncService] Failed to sync group ${g.id}:`, err);
					const msg = err instanceof Error ? err.message : String(err);
					errors.push(msg);
				}
			}

			const unsyncedSplits = await db.getUnsyncedSplits();
			for (const s of unsyncedSplits) {
				if (waiting.has(s.id) || this.cancelled.has(s.id)) continue;
				try {
					const mappedGroupId = s.groupId && idMap.has(s.groupId) ? idMap.get(s.groupId) : s.groupId;
					const payer = payerAndShares(s, auth.user.id) ?? {
						userId: auth.user.id,
						splits: [{ userId: auth.user.id, amount: String(s.amount), splitType: 'EQUAL' as const }],
					};
					// My budget choice is kept on the home screen copy
					const mine = payer.splits.find((x) => x.userId === auth.user?.id);
					const copy = (await db.getAllTransactions()).find((t) => t.id === s.id);
					if (mine && copy?.includeInBudget === false) mine.includeInBudget = false;
					const res = await expenseApi.create({
						id: s.id,
						type: 'SPLIT',
						amount: s.amount,
						description: s.title,
						currency: 'INR',
						expenseDate: s.date ? new Date(s.date).toISOString() : new Date().toISOString(),
						groupId: mappedGroupId || null,
						isSettlement: !!s.isSettlement,
						...payer,
					});
					await db.markSplitSynced(s.id, res.id);
					await db.markTransactionSynced(s.id, res.id);
					await clearQueued(s.id);
					if (this.cancelled.has(s.id)) await this.undoUpload('split', s.id, res.id);
					syncedCount++;
				} catch (err: unknown) {
					if (isTransientError(err)) throw err; // the server is busy: stop and wait
					console.error(`[SyncService] Failed to sync split ${s.id}:`, err);
					const msg = err instanceof Error ? err.message : String(err);
					errors.push(msg);
				}
			}

			// The user's own payment methods and categories, both ways
			try {
				await syncLabels();
			} catch (labelErr) {
				// Sent again next time; records sync without them
				console.warn('[SyncService] Payment methods and categories sync skipped:', labelErr);
			}

			// ── STEP 3: Downstream Sync — pull user's cloud expenses and budgets into IndexedDB ──
			try {
				const hasCache = (await db.getAllTransactions()).some((t) => t.serverId);
				const since = readSince('expenses', auth.user.id, hasCache);
				const { cursor, ids, expenses: userExpenses } = await expenseApi.getChanges(since);
				const serverExpenseIds = new Set<string>(ids);

				const queueAfterUpload = await db.getSyncQueue();
				const pendingTxRecordIds = new Set(
					queueAfterUpload.filter((q) => q.entityType === 'transaction').map((q) => q.recordId)
				);

				const allLocal = await db.getAllTransactions();

				// Reconcile deletions: remove any locally cached transactions that were deleted remotely
				for (const lt of allLocal) {
					const isSyncedOrHasServerRef = !!lt.serverId || lt.syncStatus === 'synced';
					const matchesServer = (lt.serverId && serverExpenseIds.has(lt.serverId)) || serverExpenseIds.has(lt.id);
					const isPending = pendingTxRecordIds.has(lt.id) || lt.syncStatus === 'pending';

					if (isSyncedOrHasServerRef && !matchesServer && !isPending) {
						await db.deleteTransaction(lt.id);
						if (lt.isSplit) {
							await db.deleteSplit(lt.serverId || lt.id);
						}
					}
				}

				const categoryById = new Map<string, string>();
				for (const c of categories) {
					categoryById.set(c.id, c.name);
				}
				// A stored "Other" counts as no category, or it would overwrite the better
				// guess made on this device and the guess would be sent again on every load.
				const serverCategory = (id?: string | null) => {
					const name = id ? categoryById.get(id) : undefined;
					return name && name.toLowerCase() !== 'other' ? name : undefined;
				};

				// BUG FIX #3: Build a set of split IDs queued for remote deletion.
				// The server still returns these briefly after we enqueue the delete,
				// so skip re-importing them — otherwise the deleted expense reappears
				// in Home / Stats on the next sync cycle.
				const pendingDeleteSplitServerIds = new Set<string>(
					queueAfterUpload
						.filter((q) => q.entityType === 'split' && q.action === 'delete')
						.flatMap((q) => [q.recordId, q.payload?.serverId].filter(Boolean) as string[])
				);

				// Budget choices still waiting to upload win over what the server says
				const pendingShareChoice = new Map<string, boolean>();
				for (const q of queueAfterUpload) {
					if (q.entityType === 'split' && q.action === 'update' && q.attempts < MAX_ATTEMPTS) {
						pendingShareChoice.set(q.payload.serverId || q.recordId, q.payload.includeInBudget);
					}
				}

				for (const exp of userExpenses) {
					const existingLocal = allLocal.find((lt) => lt.serverId === exp.id || lt.id === exp.id);

					if (exp.type === 'PERSONAL' || exp.type === 'INCOME') {
						const serverCat = serverCategory(exp.categoryId);
						const localCat = existingLocal?.category && existingLocal.category.toLowerCase() !== 'other'
							? existingLocal.category
							: undefined;
						const inferredCat = suggestCategoryFromText(exp.description || '');

						const resolvedCat = serverCat || localCat || (inferredCat && inferredCat.toLowerCase() !== 'other' ? inferredCat : undefined) || 'Other';

						// If server has no real category, but we resolved a valid non-Other category, backfill it to server
						if (!serverCat && resolvedCat && resolvedCat.toLowerCase() !== 'other') {
							const catIdToBackfill = matchBackfillCategory(resolvedCat, categories);
							if (catIdToBackfill && typeof expenseApi.setCategory === 'function') {
								expenseApi.setCategory(exp.id, catIdToBackfill).catch((err) => {
									console.warn('[SyncService] Failed to backfill categoryId on server:', err);
								});
							}
						}

						const newLocal: Transaction = {
							id: existingLocal ? existingLocal.id : exp.id,
							type: exp.type === 'INCOME' ? 'income' : 'expense',
							includeInBudget: exp.includeInBudget !== false,
							amount: parseFloat(exp.amount) || 0,
							description: exp.description || '',
							category: resolvedCat,
							account: existingLocal?.account || 'Default',
							date: exp.expenseDate
								? exp.expenseDate.split('T')[0]
								: exp.createdAt.split('T')[0],
							createdAt: existingLocal?.createdAt || new Date(exp.createdAt).getTime(),
							syncStatus: 'synced',
							serverId: exp.id,
						};
						await db.addTransaction(newLocal);
					} else if (exp.type === 'SPLIT' && !exp.isSettlement) {
						// Skip splits queued for deletion - server still returns them briefly.
						if (pendingDeleteSplitServerIds.has(exp.id)) continue;
						const totalAmount = parseFloat(exp.amount) || 0;
						let myShare = 0;
						const paidByMe = exp.userId === auth.user?.id;
						// What is still owed to me: a settled share is no longer lent
						const lentAmount = paidByMe ? openLent(exp.splits ?? [], exp.userId) : 0;
						let includeInBudget = true;

						if (exp.splits) {
							const mySplit = exp.splits.find(s => s.userId === auth.user?.id);
							if (mySplit) {
								myShare = parseFloat(mySplit.amount) || 0;
								includeInBudget = mySplit.includeInBudget !== false;
							}
						}
						includeInBudget = pendingShareChoice.get(exp.id) ?? includeInBudget;

						const serverCat = serverCategory(exp.categoryId);
						const localCat = existingLocal?.category && existingLocal.category.toLowerCase() !== 'other' && existingLocal.category.toLowerCase() !== 'split'
							? existingLocal.category
							: undefined;
						const inferredCat = suggestCategoryFromText(exp.description || '');
						const resolvedCat = serverCat || localCat || (inferredCat && inferredCat.toLowerCase() !== 'other' ? inferredCat : undefined) || 'Split';

						if (!serverCat && resolvedCat && resolvedCat.toLowerCase() !== 'other' && resolvedCat.toLowerCase() !== 'split') {
							const catIdToBackfill = matchBackfillCategory(resolvedCat, categories);
							if (catIdToBackfill && typeof expenseApi.setCategory === 'function') {
								expenseApi.setCategory(exp.id, catIdToBackfill).catch((err) => {
									console.warn('[SyncService] Failed to backfill categoryId on server:', err);
								});
							}
						}
						
						const newLocal: Transaction = {
							id: existingLocal ? existingLocal.id : exp.id,
							type: 'expense',
							amount: myShare,
							description: exp.description || '',
							category: resolvedCat,
							account: existingLocal?.account || 'Default',
							date: exp.expenseDate
								? exp.expenseDate.split('T')[0]
								: exp.createdAt.split('T')[0],
							createdAt: existingLocal?.createdAt || new Date(exp.createdAt).getTime(),
							syncStatus: 'synced',
							serverId: exp.id,
							isSplit: true,
							groupId: exp.groupId || undefined,
							paidByMe,
							totalAmount,
							lentAmount,
							includeInBudget,
						};
						await db.addTransaction(newLocal);
					}
				}

				// Everything is stored. A delete still waiting could fail for good, so keep asking
				// from the old point until it is through.
				if (!queueAfterUpload.some((q) => q.action === 'delete')) {
					saveCursor('expenses', auth.user.id, cursor, since === '');
				}
			} catch (downstreamErr: unknown) {
				console.warn('[SyncService] Downstream expenses sync skipped:', downstreamErr);
				const msg = downstreamErr instanceof Error ? downstreamErr.message : String(downstreamErr);
				errors.push(msg);
			}

			try {
				const serverBudgets = await budgetApi.getAll();
				const serverBudgetIds = new Set<string>(serverBudgets.map((b) => b.id));
				const localBudgets = await db.getAllBudgets();
				const queueAfterUpload = await db.getSyncQueue();
				const pendingBudgetIds = new Set(
					queueAfterUpload.filter((q) => q.entityType === 'budget').map((q) => q.recordId)
				);

				for (const lb of localBudgets) {
					const isSynced = !!lb.serverId || lb.syncStatus === 'synced';
					const matchesServer = (lb.serverId && serverBudgetIds.has(lb.serverId)) || serverBudgetIds.has(lb.id);
					const isPending = pendingBudgetIds.has(lb.id) || lb.syncStatus === 'pending';

					if (isSynced && !matchesServer && !isPending) {
						await db.deleteBudget(lb.id);
					}
				}

				for (const sb of serverBudgets) {
					const localBudget: Budget = {
						id: sb.id,
						startDate: sb.startDate ? sb.startDate.slice(0, 10) : '',
						endDate: sb.endDate ? sb.endDate.slice(0, 10) : '',
						totalLimit: parseFloat(String(sb.amount)) || 0,
						alertThreshold: sb.alertThreshold ?? 80,
						syncStatus: 'synced',
						serverId: sb.id,
					};
					await db.saveBudget(localBudget);
				}
			} catch (downstreamBudgetErr: unknown) {
				console.warn('[SyncService] Downstream budgets sync skipped:', downstreamBudgetErr);
				const msg = downstreamBudgetErr instanceof Error ? downstreamBudgetErr.message : String(downstreamBudgetErr);
				errors.push(msg);
			}

			// ── STEP 4: Instantly reload active frontend stores (Home, Budget, Split) ──
			try {
				const { useTransactionStore } = await import('../stores/transactionStore');
				await useTransactionStore.getState().reloadAll();
			} catch (reloadErr) {
				console.warn('[SyncService] Failed to reload transactionStore:', reloadErr);
			}

			try {
				const { useBudgetStore } = await import('../stores/budgetStore');
				const { todayStr } = await import('../utils/date');
				await useBudgetStore.getState().loadAllBudgets();
				await useBudgetStore.getState().loadActiveBudget(todayStr());
			} catch (reloadBudgetErr) {
				console.warn('[SyncService] Failed to reload budgetStore:', reloadBudgetErr);
			}

			try {
				const { useSplitStore } = await import('../stores/splitStore');
				await useSplitStore.getState().loadData();
			} catch (reloadSplitErr) {
				console.warn('[SyncService] Failed to reload splitStore:', reloadSplitErr);
			}

			store.setLastSyncTime(Date.now());
			if (errors.length > 0) {
				store.setLastError(errors[0]);
				this.backOff();
			} else {
				this.failureStreak = 0;
				this.nextAllowedSyncTime = 0;
			}
		} catch (globalErr: unknown) {
			console.error('[SyncService] Global sync error:', globalErr);
			const msg = globalErr instanceof Error ? globalErr.message : String(globalErr);
			store.setLastError(msg);
			errors.push(msg);
			this.backOff();
		} finally {
			this.syncLock = false;
			this.cancelled.clear();
			store.setSyncing(false);
			await this.refreshPendingCount();
		}

		return { syncedCount, errors };
	}
}

export const syncService = new SyncService();
