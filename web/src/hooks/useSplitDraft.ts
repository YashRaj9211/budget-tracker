import { useCallback, useEffect, useMemo, useState } from 'react';
import { categoryApi, expenseApi, friendshipApi, type ApiCategory, type FriendItem, type SplitType } from '../api/financeHubApi';
import { matchCategoryToApi } from '../utils/categoryMatcher';
import { suggestCategoryFromText } from '../utils/indianCategoryIcons';
import { useAuthStore } from '../stores/authStore';
import { useSplitStore } from '../stores/splitStore';
import { computeSplits, remainderForLastBlank, type SplitResult } from '../utils/splitMath';
import { loadEntryDefaults, saveEntryDefaults } from '../utils/entryDefaults';
import * as db from '../db';
import { syncService } from '../services/syncService';
import type { SplitExpense } from '../types/split';
import type { Transaction } from '../types';

export interface Person {
	id: string;
	name: string;
}

export type SplitWith = 'group' | 'friends';

/** Pull a readable message out of an API error. */
export function errorMessage(err: unknown, fallback = 'Something went wrong. Please try again.'): string {
	const e = err as { response?: { data?: { error?: string } }; message?: string };
	return e?.response?.data?.error || e?.message || fallback;
}

/**
 * All the state behind the "split this expense" form: group or friends, who paid,
 * who shares it, and how it is divided.
 */
export function useSplitDraft({
	active,
	allowFriends = true,
	amount,
	fixedGroupId,
}: {
	active: boolean;
	allowFriends?: boolean;
	amount: number;
	/** Pin the expense to this group: no friends mode and no group picker. */
	fixedGroupId?: string;
}) {
	const me = useAuthStore((s) => s.user);
	const groups = useSplitStore((s) => s.groups);
	const selectedGroupId = useSplitStore((s) => s.selectedGroupId);
	const loadGroups = useSplitStore((s) => s.loadData);

	const [friends, setFriends] = useState<FriendItem[]>([]);
	const [categories, setCategories] = useState<ApiCategory[]>([]);
	const [loadError, setLoadError] = useState<string | null>(null);
	const [ready, setReady] = useState(false); // groups and friends have been fetched (or failed to)

	const [splitWith, setSplitWith] = useState<SplitWith | null>(null); // null = last used
	const [groupChoice, setGroupChoice] = useState('');
	const [chosen, setChosen] = useState<Set<string> | null>(null); // null = the default people
	const [payerChoice, setPayerChoice] = useState('');
	const [splitType, setType] = useState<SplitType>('EQUAL');
	const [values, setValues] = useState<Record<string, string>>({});

	// Load groups, friends and categories the first time the split form is shown
	useEffect(() => {
		if (!active || !me) return;
		let cancelled = false;
		Promise.all([friendshipApi.getAcceptedFriends(), categoryApi.list(), groups.length === 0 ? loadGroups() : Promise.resolve()])
			.then(([f, c]) => {
				if (cancelled) return;
				setFriends(f || []);
				setCategories(c || []);
				setLoadError(null);
			})
			.catch((err) => {
				if (!cancelled) setLoadError(errorMessage(err, 'Could not load your groups and friends.'));
			})
			.finally(() => {
				if (!cancelled) setReady(true);
			});
		return () => {
			cancelled = true;
		};
		// eslint-disable-next-line react-hooks/exhaustive-deps
	}, [active, me?.id]);

	// What was used last time. Re-read each time the form opens, so it is always current.
	// eslint-disable-next-line react-hooks/exhaustive-deps
	const last = useMemo(() => loadEntryDefaults(me?.id), [me?.id, active]);

	// Effective choices (fall back to sensible defaults without extra effects)
	const lockedGroup = Boolean(fixedGroupId);
	const mode: SplitWith = lockedGroup || !allowFriends ? 'group' : (splitWith ?? last.splitWith ?? (groups.length === 0 && friends.length > 0 ? 'friends' : 'group'));
	const groupId = lockedGroup
		? (fixedGroupId as string)
		: groups.some((g) => g.id === groupChoice)
		? groupChoice
		: groups.some((g) => g.id === last.groupId)
		? (last.groupId as string)
		: groups.some((g) => g.id === selectedGroupId)
			? (selectedGroupId as string)
			: groups[0]?.id ?? '';
	const group = groups.find((g) => g.id === groupId);

	// Everyone who can be part of this expense (always includes me)
	const people: Person[] = useMemo(() => {
		if (!me) {
			if (mode === 'group' && group?.members) {
				return group.members.map((name) => ({ id: name, name }));
			}
			return [];
		}
		if (mode === 'group') {
			if (group?.memberDetails && group.memberDetails.length > 0) {
				return group.memberDetails.map((m) => ({ id: m.id, name: me && m.id === me.id ? 'You' : m.name }));
			}
			return (group?.members ?? ['You']).map((name) => ({ id: name, name }));
		}
		return [{ id: me.id, name: 'You' }, ...friends.map((f) => ({ id: f.user_id, name: f.name }))];
	}, [me, mode, group, friends]);

	// Group mode starts with everyone. Friends mode starts with the people from last time,
	// or everyone if there is only 1 friend, or just 'You'.
	const selectedIds = useMemo(() => {
		if (chosen) return people.filter((p) => chosen.has(p.id)).map((p) => p.id);
		if (mode === 'group') return people.map((p) => p.id);
		const again = people.filter((p) => last.friendIds?.includes(p.id)).map((p) => p.id);
		if (again.some((id) => id !== me?.id)) return again;
		if (people.length === 2) return people.map((p) => p.id);
		return me ? [me.id] : [];
	}, [chosen, people, mode, me, last]);

	const payerId = people.some((p) => p.id === payerChoice) ? payerChoice : me?.id ?? people[0]?.id ?? '';

	const toggle = useCallback(
		(id: string) => {
			const next = new Set(selectedIds);
			if (next.has(id)) next.delete(id);
			else next.add(id);
			setChosen(next);
		},
		[selectedIds]
	);

	const selectAll = useCallback(() => {
		setChosen(new Set(people.map((p) => p.id)));
	}, [people]);

	const switchMode = (m: SplitWith) => {
		setSplitWith(m);
		setChosen(null);
		setValues({});
		setPayerChoice('');
	};
	const switchGroup = (id: string) => {
		setGroupChoice(id);
		setChosen(null);
		setValues({});
		setPayerChoice('');
	};
	// "50" means something different as an amount, a percentage or a share, so start fresh
	const setSplitType = (t: SplitType) => {
		setType(t);
		setValues({});
	};
	const setValue = (id: string, v: string) => setValues((prev) => ({ ...prev, [id]: v }));

	const divide = useCallback(
		(total: number): { result: SplitResult; autoFilled: { userId: string; value: string } | null } => {
			if (mode === 'group' && selectedIds.length === 0) {
				const ok = Math.round(total * 100) > 0;
				return { result: ok ? { ok: true, splits: [] } : { ok: false, error: 'Enter an amount first' }, autoFilled: null };
			}
			const typed = selectedIds.map((id) => ({ userId: id, value: values[id] ?? (splitType === 'SHARES' ? '1' : undefined) }));
			const autoFilled = remainderForLastBlank(total, splitType, typed);
			const filled = typed.map((p) => (p.userId === autoFilled?.userId ? autoFilled : p));
			return { result: computeSplits(total, splitType, filled, payerId), autoFilled };
		},
		[mode, splitType, selectedIds, values, payerId]
	);
	const { result, autoFilled } = useMemo(() => divide(amount), [divide, amount]);

	const missingTarget = mode === 'group' && !group ? 'Create a group first, or split with friends' : mode === 'friends' && friends.length === 0 ? 'Add a friend first' : null;
	const nobodyElse = mode !== 'group' && (selectedIds.length === 0 || (selectedIds.length === 1 && selectedIds[0] === payerId));
	/** Set when we don't know who to split with yet (nothing to do with the amount). */
	const targetError = missingTarget ?? (nobodyElse ? 'Choose who to split with' : null);
	/** What I spend on this bill and what I only lend. */
	const paidByMe = !!me && payerId === me.id;
	const myShare = result.ok ? Number(result.splits.find((s) => s.userId === me?.id)?.amount ?? 0) : 0;
	const lent = result.ok && paidByMe && result.splits.length > 0 ? Math.round((amount - myShare) * 100) / 100 : 0;
	const error = targetError ?? (result.ok ? null : result.error);

	/** Send the expense to the server and refresh data, or save locally if offline. */
	const submit = async (info: {
		description: string;
		date: string;
		amount: number;
		category?: string;
		account?: string;
		/** false leaves my share out of my budget */
		includeInBudget?: boolean;
	}) => {
		// Divide the amount being saved: voice entries are saved without going through the form
		const { result } = divide(info.amount);
		if (targetError) throw new Error(targetError);
		if (!result.ok) throw new Error(result.error);

		saveEntryDefaults(me?.id, mode === 'group' ? { splitWith: mode, groupId } : { splitWith: mode, friendIds: selectedIds });

		const matchedFromInfo = info.category ? matchCategoryToApi(info.category, categories) : null;
		const inferredCat = suggestCategoryFromText(info.description);
		const matchedFromInferred = inferredCat ? matchCategoryToApi(inferredCat, categories) : null;
		const effectiveCatId = matchedFromInfo || matchedFromInferred || null;

		const includeInBudget = info.includeInBudget !== false;
		// Chosen before the first try, so a retry after a lost answer is not a second expense
		const localId = crypto.randomUUID();
		const payload = {
			id: localId,
			type: 'SPLIT' as const,
			amount: info.amount,
			description: info.description,
			currency: 'INR',
			expenseDate: info.date ? new Date(info.date).toISOString() : new Date().toISOString(),
			groupId: mode === 'group' ? groupId : null,
			categoryId: effectiveCatId || null,
			userId: payerId,
			splits: result.splits.map((s) => (s.userId === me?.id ? { ...s, includeInBudget } : s)),
		};

		if (navigator.onLine) {
			try {
				const createdExpense = await expenseApi.create(payload);
				await loadGroups();

				// Mirror personal share to local Transactions so the home screen feed and stats
				// reflect this expense immediately with the selected category and payment method (account).
				const totalAmount = parseFloat(String(createdExpense.amount)) || info.amount;
				let myShare = 0;
				const paidByMe = createdExpense.userId === (me?.id ?? payerId);
				let lentAmount = 0;
				if (createdExpense.splits) {
					const mySplit = createdExpense.splits.find((s: any) => s.userId === me?.id);
					if (mySplit) myShare = parseFloat(String(mySplit.amount)) || 0;
				} else {
					myShare = totalAmount;
				}
				if (paidByMe) {
					lentAmount = totalAmount - myShare;
				}

				const newLocal: Transaction = {
					id: createdExpense.id,
					type: 'expense',
					amount: myShare,
					description: createdExpense.description || info.description,
					category: info.category || 'Split',
					account: info.account || 'Cash',
					date: info.date,
					createdAt: new Date(createdExpense.createdAt || Date.now()).getTime(),
					syncStatus: 'synced',
					serverId: createdExpense.id,
					isSplit: true,
					groupId: mode === 'group' ? groupId : undefined,
					paidByMe,
					totalAmount,
					lentAmount,
					includeInBudget,
				};
				await db.addTransaction(newLocal);
				const { useTransactionStore } = await import('../stores/transactionStore');
				await useTransactionStore.getState().reloadAll();
				return;
			} catch (err: unknown) {
				console.warn('[useSplitDraft] Server create failed. Checking if offline fallback applies:', err);
				const status = (err as { response?: { status?: number } })?.response?.status;
				if (typeof status === 'number' && status >= 400 && status < 500) {
					throw err;
				}
			}
		}

		// Offline fallback: save locally in IndexedDB & queue sync
		const payerPerson = people.find((p) => p.id === payerId);
		const splitExpense: SplitExpense = {
			id: localId,
			groupId: mode === 'group' ? groupId : '',
			title: info.description,
			amount: info.amount,
			paidBy: payerPerson?.name || 'You',
			paidById: payerId,
			splitAmong: people.filter((p) => selectedIds.includes(p.id)).map((p) => p.name),
			splitAmongIds: selectedIds,
			...(result.splits.length > 0 && { splitAmounts: result.splits.map((s) => Number(s.amount)) }),
			date: info.date,
			createdAt: Date.now(),
			syncStatus: 'pending',
		};

		await db.saveSplit(splitExpense);

		useSplitStore.setState((s) => ({
			splits: [splitExpense, ...s.splits],
		}));

		// Mirror personal share to local transactions for offline support
		let myShare = 0;
		const paidByMe = payerId === me?.id;
		if (result.splits) {
			const mySplit = result.splits.find((s) => s.userId === me?.id);
			if (mySplit) myShare = parseFloat(String(mySplit.amount)) || 0;
		} else {
			myShare = info.amount;
		}
		const lentAmount = paidByMe ? info.amount - myShare : 0;

		const newLocalTx: Transaction = {
			id: localId,
			type: 'expense',
			amount: myShare,
			description: info.description,
			category: info.category || 'Split',
			account: info.account || 'Cash',
			date: info.date,
			createdAt: Date.now(),
			syncStatus: 'pending',
			serverId: undefined,
			isSplit: true,
			groupId: mode === 'group' ? groupId : undefined,
			paidByMe,
			totalAmount: info.amount,
			lentAmount,
			includeInBudget,
		};
		await db.addTransaction(newLocalTx);
		// Queue it only once both records are saved: syncing can start right away and links them
		await syncService.enqueue({
			entityType: 'split',
			action: 'create',
			recordId: localId,
			payload,
		});
		const { useTransactionStore } = await import('../stores/transactionStore');
		await useTransactionStore.getState().reloadAll();
	};

	const reset = () => {
		setChosen(null);
		setValues({});
		setType('EQUAL');
		setSplitWith(null);
		setGroupChoice('');
		setPayerChoice('');
	};

	return {
		mode, switchMode, allowFriends: allowFriends && !lockedGroup, lockedGroup,
		groups, group, groupId, switchGroup,
		people, selectedIds, toggle, selectAll,
		payerId, setPayerChoice,
		splitType, setSplitType, values, setValue, autoFilled,
		amount, myShare, lent, ready, loadError, targetError, error, result, submit, reset,
	};
}

export type SplitDraft = ReturnType<typeof useSplitDraft>;
