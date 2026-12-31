import { create } from 'zustand';
import type { Transaction, DayGroup } from '../types';
import * as db from '../db';
import { toMonthKey, getDayName, getDayNum } from '../utils/date';
import { transactionsInitialState } from './initialState';
import { expenseApi, categoryApi, type ApiCategory } from '../api/financeHubApi';
import { useAuthStore } from './authStore';
import { syncService } from '../services/syncService';
import { suggestCategoryFromText } from '../utils/indianCategoryIcons';
import { matchCategoryToApi, matchBackfillCategory } from '../utils/categoryMatcher';

let cachedCategories: ApiCategory[] | null = null;
let lastCategoryFetch = 0;

export async function resolveCategoryId(
	categoryName?: string,
	match = matchCategoryToApi
): Promise<string | null> {
	if (!categoryName) return null;
	const now = Date.now();
	if (!cachedCategories || now - lastCategoryFetch > 60000) {
		try {
			cachedCategories = await categoryApi.list();
			lastCategoryFetch = now;
		} catch (err) {
			console.warn('[transactionStore] Failed to fetch categories:', err);
		}
	}
	if (cachedCategories && cachedCategories.length > 0) {
		return match(categoryName, cachedCategories);
	}
	return null;
}

// ── State Shape ──

interface TransactionState {
	transactions: Transaction[]; // current month's transactions
	allTransactions: Transaction[]; // all transactions (for date-range budget calculations)
	selectedYear: number;
	selectedMonth: number; // 0-indexed
	isLoading: boolean;
	loadError: string | null;
	editingTransaction: Transaction | null;

	// Actions
	loadMonth: (year: number, month: number) => Promise<void>;
	loadAllTransactions: () => Promise<void>;
	setSelectedMonth: (year: number, month: number) => Promise<void>;
	addTransaction: (data: Omit<Transaction, 'id' | 'createdAt'>) => Promise<void>;
	deleteTransaction: (id: string) => Promise<void>;
	editTransaction: (id: string, data: Partial<Transaction>) => Promise<void>;
	/** Counts my share of a split in my budget, or leaves it out. */
	setShareInBudget: (id: string, includeInBudget: boolean) => Promise<void>;
	setEditingTransaction: (transaction: Transaction | null) => void;
	reloadAll: () => Promise<void>;
}

// ── Store ──

export const useTransactionStore = create<TransactionState>((set, get) => ({
	//all the initial states here
	...transactionsInitialState,

	setEditingTransaction(transaction) {
		set({ editingTransaction: transaction });
	},

	async loadMonth(year, month) {
		set({ isLoading: true });
		const monthKey = toMonthKey(year, month);
		let transactions = await db.getTransactionsByMonth(monthKey);

		// Auto-recover any transactions marked as 'Other' or missing category
		let hasRecovered = false;
		for (const t of transactions) {
			if (!t.category || t.category.toLowerCase() === 'other') {
				const inferred = suggestCategoryFromText(t.description);
				if (inferred && inferred.toLowerCase() !== 'other') {
					t.category = inferred;
					await db.addTransaction(t);
					hasRecovered = true;
					if (t.serverId) {
						resolveCategoryId(inferred, matchBackfillCategory).then((catId) => {
							if (catId && t.serverId) {
								expenseApi.setCategory(t.serverId, catId).catch(() => {});
							}
						});
					}
				}
			}
		}

		if (hasRecovered) {
			transactions = await db.getTransactionsByMonth(monthKey);
		}

		// Sort newest first within each day, days descending
		transactions.sort((a, b) => b.createdAt - a.createdAt);
		set({ transactions, selectedYear: year, selectedMonth: month, isLoading: false, loadError: null });
	},

	async loadAllTransactions() {
		let all = await db.getAllTransactions();
		let hasRecovered = false;
		for (const t of all) {
			if (!t.category || t.category.toLowerCase() === 'other') {
				const inferred = suggestCategoryFromText(t.description);
				if (inferred && inferred.toLowerCase() !== 'other') {
					t.category = inferred;
					await db.addTransaction(t);
					hasRecovered = true;
					if (t.serverId) {
						resolveCategoryId(inferred, matchBackfillCategory).then((catId) => {
							if (catId && t.serverId) {
								expenseApi.setCategory(t.serverId, catId).catch(() => {});
							}
						});
					}
				}
			}
		}
		if (hasRecovered) {
			all = await db.getAllTransactions();
		}
		set({ allTransactions: all });
	},

	async setSelectedMonth(year, month) {
		set({ selectedYear: year, selectedMonth: month });
		await get().loadMonth(year, month);
	},

	async addTransaction(data) {
		const transaction: Transaction = {
			...data,
			id: crypto.randomUUID(),
			createdAt: Date.now(),
			syncStatus: 'pending',
		};
		syncService.uploading.add(transaction.id); // uploaded below, so a sync meanwhile must not send it too
		// Save locally immediately for 100% offline-first availability
		await db.addTransaction(transaction);

		// Show it right away. Syncing happens in the background so the UI never waits on the
		// network (and nothing changes when there is no connection).
		const { selectedYear, selectedMonth } = get();
		const txMonthKey = data.date.slice(0, 7); // 'YYYY-MM'
		if (txMonthKey === toMonthKey(selectedYear, selectedMonth)) {
			await get().loadMonth(selectedYear, selectedMonth);
		}
		// Always refresh allTransactions so the budget card stays in sync
		await get().loadAllTransactions();

		const upload = async () => {
			const auth = useAuthStore.getState();
			if (auth.isAuthenticated && navigator.onLine) {
				try {
					const catId = await resolveCategoryId(data.category);
					const created = await expenseApi.create({
						id: transaction.id,
						type: data.type === 'income' ? 'INCOME' : 'PERSONAL',
						includeInBudget: data.includeInBudget !== false,
						amount: data.amount,
						description: data.description || 'Personal Transaction',
						currency: 'INR',
						expenseDate: data.date ? new Date(data.date).toISOString() : new Date().toISOString(),
						categoryId: catId,
					});
					if (!(await db.getTransaction(transaction.id))) {
						// Deleted here while it was uploading
						await syncService.undoUpload('transaction', transaction.id, created.id);
						return;
					}
					transaction.syncStatus = 'synced';
					transaction.serverId = created.id;
					await db.addTransaction(transaction);
					await get().loadAllTransactions();
					const { selectedYear: y, selectedMonth: m } = get();
					if (txMonthKey === toMonthKey(y, m)) await get().loadMonth(y, m);
					return;
				} catch (err) {
					console.warn('[transactionStore] Background sync failed. Enqueuing for retry:', err);
				}
			}
			if (!(await db.getTransaction(transaction.id))) return; // deleted meanwhile
			// Offline, signed out, or the request failed: queue it for the sync service.
			await syncService.enqueue({
				entityType: 'transaction',
				action: 'create',
				recordId: transaction.id,
				payload: transaction,
			});
		};
		void upload().finally(() => syncService.uploading.delete(transaction.id));
	},

	async deleteTransaction(id) {
		await syncService.cancelUpload(id);
		const existing = await db.getTransaction(id);
		if (existing?.serverId) {
			const auth = useAuthStore.getState();
			if (auth.isAuthenticated && navigator.onLine) {
				try {
					await expenseApi.delete(existing.serverId);
				} catch (err) {
					console.warn('[transactionStore] Cloud delete failed. Enqueuing:', err);
					await syncService.enqueue({
						entityType: 'transaction',
						action: 'delete',
						recordId: id,
						payload: { serverId: existing.serverId },
					});
				}
			} else {
				await syncService.enqueue({
					entityType: 'transaction',
					action: 'delete',
					recordId: id,
					payload: { serverId: existing.serverId },
				});
			}
		}

		await db.deleteTransaction(id);
		if (existing?.isSplit) {
			// The split itself goes too, or it would stay in its group and still be uploaded
			const ids = [id, existing.serverId].filter((x): x is string => !!x);
			for (const splitId of ids) await db.deleteSplit(splitId);
			const { useSplitStore } = await import('./splitStore');
			useSplitStore.setState((s) => ({ splits: s.splits.filter((x) => !ids.includes(x.id)) }));
		}
		const { selectedYear, selectedMonth } = get();
		await get().loadMonth(selectedYear, selectedMonth);
		await get().loadAllTransactions();
	},

	async editTransaction(id, data) {
		const existing = await db.getTransaction(id);
		if (!existing) throw new Error('Transaction not found');
		// This record only holds my share. Saving it as a normal expense would overwrite the bill
		// on the server and delete everyone else's share.
		if (existing.isSplit) throw new Error('Split expenses cannot be edited here');
		// id and createdAt never change; everything else can be edited
		const updated: Transaction = {
			...existing,
			...data,
			id: existing.id,
			createdAt: existing.createdAt,
			syncStatus: 'pending',
		};
		if (!(updated.amount > 0) || !updated.date) throw new Error('Amount and date are required');
		await db.addTransaction(updated); // IndexedDB "put" replaces the old record

		await syncService.dropQueued(id); // this version replaces any that is still waiting
		const auth = useAuthStore.getState();
		if (existing.serverId) {
			if (auth.isAuthenticated && navigator.onLine) {
				try {
					const catId = await resolveCategoryId(updated.category);
					await expenseApi.update(existing.serverId, {
						amount: updated.amount,
						description: updated.description,
						type: updated.type === 'income' ? 'INCOME' : 'PERSONAL',

						includeInBudget: updated.includeInBudget !== false,
						expenseDate: updated.date ? new Date(updated.date).toISOString() : new Date().toISOString(),
						categoryId: catId,
					});
					updated.syncStatus = 'synced';
					await db.addTransaction(updated);
				} catch (err) {
					console.warn('[transactionStore] Cloud update failed. Enqueuing:', err);
					await syncService.enqueue({
						entityType: 'transaction',
						action: 'update',
						recordId: id,
						payload: { serverId: existing.serverId, ...updated },
					});
				}
			} else {
				await syncService.enqueue({
					entityType: 'transaction',
					action: 'update',
					recordId: id,
					payload: { serverId: existing.serverId, ...updated },
				});
			}
		} else {
			// Created offline, not yet synced: enqueue create
			await syncService.enqueue({
				entityType: 'transaction',
				action: 'create',
				recordId: id,
				payload: updated,
			});
		}

		await get().reloadAll();
	},

	async setShareInBudget(id, includeInBudget) {
		const existing = await db.getTransaction(id);
		if (!existing?.isSplit) throw new Error('Split not found');
		// The bill itself does not change, so its own sync status stays as it is
		await db.addTransaction({ ...existing, includeInBudget });
		await get().reloadAll();

		// Always through the queue: it survives being offline, and a split that is not uploaded
		// yet goes first. Only the last choice matters.
		for (const q of await db.getSyncQueue()) {
			if (q.recordId === id && q.entityType === 'split' && q.action === 'update') await db.removeSyncQueueItem(q.id);
		}
		await syncService.enqueue({
			entityType: 'split',
			action: 'update',
			recordId: id,
			payload: { serverId: existing.serverId, includeInBudget },
		});
	},

	async reloadAll() {
		const { selectedYear, selectedMonth } = get();
		await get().loadMonth(selectedYear, selectedMonth);
		await get().loadAllTransactions();
	},


}));

// ── Derived Selectors ──

/** Group transactions by date, sorted by date descending. */
export function useDayGroups(): DayGroup[] {
	const transactions = useTransactionStore((s) => s.transactions);

	const groupMap = new Map<string, Transaction[]>();
	for (const t of transactions) {
		const list = groupMap.get(t.date) ?? [];
		list.push(t);
		groupMap.set(t.date, list);
	}

	const groups: DayGroup[] = [];
	for (const [date, txns] of groupMap) {
		groups.push({
			date,
			dayNum: getDayNum(date),
			dayName: getDayName(date),
			transactions: txns,
			income: txns.filter((t) => t.type === 'income').reduce((sum, t) => sum + t.amount, 0),
			expense: txns.filter((t) => t.type === 'expense').reduce((sum, t) => sum + t.amount, 0),
		});
	}

	// Sort by date descending (newest day first)
	groups.sort((a, b) => b.date.localeCompare(a.date));
	return groups;
}

/** Expenses counted in a budget (inside its date range, not excluded), grouped by day, newest first. */
export function useBudgetDayGroups(
	startDate: string | null | undefined,
	endDate: string | null | undefined,
): DayGroup[] {
	const allTransactions = useTransactionStore((s) => s.allTransactions);
	if (!startDate || !endDate) return [];

	const groupMap = new Map<string, Transaction[]>();
	for (const t of allTransactions) {
		if (t.type !== 'expense' || t.includeInBudget === false) continue;
		if (t.date < startDate || t.date > endDate) continue;
		const list = groupMap.get(t.date) ?? [];
		list.push(t);
		groupMap.set(t.date, list);
	}

	const groups: DayGroup[] = [];
	for (const [date, txns] of groupMap) {
		groups.push({
			date,
			dayNum: getDayNum(date),
			dayName: getDayName(date),
			transactions: txns,
			income: 0,
			expense: txns.reduce((sum, t) => sum + t.amount, 0),
		});
	}
	groups.sort((a, b) => b.date.localeCompare(a.date));
	return groups;
}

/** Monthly totals for the current selection. */
export function useMonthlyTotals(): { income: number; expense: number } {
	const transactions = useTransactionStore((s) => s.transactions);
	let income = 0;
	let expense = 0;
	for (const t of transactions) {
		if (t.type === 'income') income += t.amount;
		else expense += t.amount;
	}
	return { income, expense };
}

/** Today's expense total — used to show over/under daily allowance (skips excluded-from-budget). */
export function useTodayExpense(todayDateStr: string): number {
	const allTransactions = useTransactionStore((s) => s.allTransactions);
	return allTransactions
		.filter((t) => t.type === 'expense' && t.date === todayDateStr && t.includeInBudget !== false)
		.reduce((sum, t) => sum + t.amount, 0);
}

/** Totals for transactions within a date range, drawn from the full allTransactions list.
 * Note: expense total skips transactions with includeInBudget === false for budget evaluation. */
export function useDateRangeTotals(
	startDate: string | null | undefined,
	endDate: string | null | undefined,
): { income: number; expense: number } {
	const allTransactions = useTransactionStore((s) => s.allTransactions);
	if (!startDate || !endDate) return { income: 0, expense: 0 };
	let income = 0;
	let expense = 0;
	for (const t of allTransactions) {
		if (t.date >= startDate && t.date <= endDate) {
			if (t.type === 'income') income += t.amount;
			else if (t.includeInBudget !== false) expense += t.amount;
		}
	}
	return { income, expense };
}
