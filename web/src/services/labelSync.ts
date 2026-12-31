/**
 * Keeps the names a person made (payment methods and categories) the same on all their devices.
 *
 * Nothing records each edit. The names on this device are compared with what the server and this
 * device last agreed on (the snapshot): the differences are sent, and every name comes back.
 * That covers edits made offline, and a removal is kept as a removal, not uploaded again.
 */
import { openDB } from 'idb';
import apiClient from '../api/client';
import * as db from '../db';
import { useAuthStore } from '../stores/authStore';
import { usePaymentMethodStore, type PaymentMethod } from '../stores/paymentMethodStore';
import { DEFAULT_ACCOUNTS, DEFAULT_CATEGORIES } from '../types';

export type LabelKind = 'CATEGORY' | 'METHOD' | 'METHOD_DETAIL';

export interface ServerLabel {
	kind: LabelKind;
	name: string;
	details?: Partial<PaymentMethod> | null;
	deleted: boolean;
}

interface LabelChange extends Omit<ServerLabel, 'deleted'> {
	deleted?: boolean;
	ifAbsent?: boolean;
}

interface Entry {
	name: string;
	/** What has to differ for the entry to be sent again. */
	sig: string;
	details?: Partial<PaymentMethod>;
}

/** Entries of one kind, by lower-cased name. */
export type Entries = Record<string, Entry>;

const MAX_NAME = 100;
const MAX_CHANGES = 500;

export const keyOf = (name: string) => name.trim().toLowerCase();

export function nameEntries(names: string[]): Entries {
	const entries: Entries = {};
	for (const name of names) {
		if (name.trim() && name.trim().length <= MAX_NAME) entries[keyOf(name)] = { name, sig: '' };
	}
	return entries;
}

/** The server stores JSON with its own key order, so the signature lists the fields itself. */
function detailEntry(m: PaymentMethod | (Partial<PaymentMethod> & { name: string })): Entry {
	const details: Partial<PaymentMethod> = {
		id: m.id,
		kind: m.kind,
		linkedAccountIds: m.linkedAccountIds ?? [],
		linkDates: m.linkDates ?? {},
		transactionAccounts: m.transactionAccounts ?? [],
		note: m.note,
		createdAt: m.createdAt,
	};
	const sig = JSON.stringify([
		details.kind,
		details.linkedAccountIds,
		Object.entries(details.linkDates ?? {}).sort(([a], [b]) => a.localeCompare(b)),
		details.transactionAccounts,
		details.note ?? '',
	]);
	return { name: m.name, sig, details };
}

export function detailEntries(methods: PaymentMethod[]): Entries {
	const entries: Entries = {};
	for (const m of methods) {
		if (m.name.trim() && m.name.trim().length <= MAX_NAME) entries[keyOf(m.name)] = detailEntry(m);
	}
	return entries;
}

/** A method the app made by itself from an account name: nothing the user chose. */
const isUntouched = (e: Entry) =>
	!e.details?.note &&
	!e.details?.linkedAccountIds?.length &&
	(e.details?.transactionAccounts ?? []).every((a) => keyOf(a) === keyOf(e.name));

/**
 * What to send for one kind. With no snapshot (the first sync of this device) only what differs
 * from a fresh install is sent, and it never overrides what the server already has.
 */
export function diffLabels(kind: LabelKind, local: Entries, snapshot: Entries | null, defaults: string[] = [], removed: string[] = []): LabelChange[] {
	const changes: LabelChange[] = [];
	if (!snapshot) {
		const builtIn = new Set(defaults.map(keyOf));
		for (const [key, e] of Object.entries(local)) {
			if (!builtIn.has(key)) changes.push({ kind, name: e.name, details: e.details, ifAbsent: true });
		}
		for (const name of [...defaults, ...removed]) {
			if (!local[keyOf(name)]) changes.push({ kind, name, deleted: true, ifAbsent: true });
		}
		return changes;
	}
	for (const [key, e] of Object.entries(local)) {
		if (snapshot[key]?.sig === e.sig) continue;
		const ifAbsent = kind === 'METHOD_DETAIL' && !snapshot[key] && isUntouched(e);
		changes.push({ kind, name: e.name, details: e.details, ...(ifAbsent ? { ifAbsent } : {}) });
	}
	for (const [key, e] of Object.entries(snapshot)) {
		if (!local[key]) changes.push({ kind, name: e.name, deleted: true });
	}
	return changes;
}

/**
 * Folds the server's answer into this device. A name edited here while the request was on its way
 * is left alone, and the next sync sends it.
 *
 * Returns the rows to apply here and the new snapshot.
 */
export function mergeLabels(rows: ServerLabel[], sent: Entries, now: Entries) {
	const snapshot: Entries = { ...sent };
	const apply: ServerLabel[] = [];
	for (const row of rows) {
		const key = keyOf(row.name);
		if (now[key]?.sig !== sent[key]?.sig) continue;
		const entry = row.kind === 'METHOD_DETAIL' ? detailEntry({ ...row.details, name: row.name }) : { name: row.name, sig: '' };
		if (row.deleted) delete snapshot[key];
		else snapshot[key] = entry;
		if (row.deleted ? !!now[key] : now[key]?.sig !== entry.sig) apply.push(row);
	}
	return { snapshot, apply };
}

// ── This device ──

interface NameSnapshot {
	CATEGORY: Entries;
	METHOD: Entries;
}

// Each snapshot lives in the same storage as the data it describes. If the browser drops one
// storage, its snapshot goes too, and nothing is mistaken for a removal.
const openSnapshots = () =>
	openDB('budget-tracker-labels', 1, {
		upgrade(idb) {
			idb.createObjectStore('snapshots');
		},
	});
const detailKey = (userId: string) => `labels.details.${userId}`;

async function readNameSnapshot(userId: string): Promise<NameSnapshot | null> {
	return (await (await openSnapshots()).get('snapshots', userId)) ?? null;
}

function readDetailSnapshot(userId: string): Entries | null {
	try {
		return JSON.parse(localStorage.getItem(detailKey(userId)) ?? 'null') as Entries | null;
	} catch {
		return null;
	}
}

/** Call on log out: the lists belong to the account, and the next one must not inherit them. */
export async function clearLabelData(): Promise<void> {
	usePaymentMethodStore.setState({ methods: [], deletedMethodNames: [] });
	try {
		Object.keys(localStorage)
			.filter((k) => k.startsWith('labels.details.'))
			.forEach((k) => localStorage.removeItem(k));
		await (await openSnapshots()).clear('snapshots');
	} catch (err) {
		console.warn('[labelSync] Could not clear snapshots:', err);
	}
}

async function readLocal() {
	await db.seedCategories();
	await db.seedAccounts();
	return {
		CATEGORY: nameEntries(await db.getCategories()),
		METHOD: nameEntries(await db.getAccounts()),
		METHOD_DETAIL: detailEntries(usePaymentMethodStore.getState().methods),
	};
}

async function applyNames(rows: ServerLabel[], names: () => Promise<string[]>, add: (n: string) => Promise<void>, remove: (n: string) => Promise<void>) {
	for (const row of rows) {
		const existing = (await names()).filter((n) => keyOf(n) === keyOf(row.name));
		if (row.deleted) for (const name of existing) await remove(name);
		else if (existing.length === 0) await add(row.name);
	}
}

function applyDetails(rows: ServerLabel[]) {
	if (rows.length === 0) return;
	usePaymentMethodStore.setState((s) => {
		let methods = s.methods;
		let removed = s.deletedMethodNames ?? [];
		for (const row of rows) {
			const key = keyOf(row.name);
			const at = methods.findIndex((m) => keyOf(m.name) === key);
			removed = removed.filter((n) => keyOf(n) !== key);
			if (row.deleted) {
				methods = methods.filter((m) => keyOf(m.name) !== key);
				removed = [...removed, key];
				continue;
			}
			const { details } = detailEntry({ ...row.details, name: row.name });
			const method = {
				...details,
				id: details?.id ?? crypto.randomUUID(),
				kind: details?.kind ?? 'OTHER',
				createdAt: details?.createdAt ?? Date.now(),
				name: row.name,
			} as PaymentMethod;
			methods = at < 0 ? [...methods, method] : methods.map((m, i) => (i === at ? method : m));
		}
		return { methods, deletedMethodNames: removed };
	});
}

async function runSync(pull: boolean): Promise<void> {
	const userId = useAuthStore.getState().user?.id;
	if (!userId || !useAuthStore.getState().isAuthenticated || !navigator.onLine) return;

	const sent = await readLocal();
	const names = await readNameSnapshot(userId);
	const changes = [
		...diffLabels('CATEGORY', sent.CATEGORY, names?.CATEGORY ?? null, DEFAULT_CATEGORIES),
		...diffLabels('METHOD', sent.METHOD, names?.METHOD ?? null, DEFAULT_ACCOUNTS),
		...diffLabels('METHOD_DETAIL', sent.METHOD_DETAIL, readDetailSnapshot(userId), [], usePaymentMethodStore.getState().deletedMethodNames ?? []),
	];
	if (!pull && changes.length === 0) return;

	let labels: ServerLabel[] = [];
	let from = 0;
	do {
		const res = await apiClient.post<{ labels: ServerLabel[] }>('/api/_private/v1/labels/sync', {
			changes: changes.slice(from, from + MAX_CHANGES),
		});
		labels = res.data.labels;
		from += MAX_CHANGES;
	} while (from < changes.length);

	// Signed out or switched account while waiting: this answer belongs to someone else
	if (useAuthStore.getState().user?.id !== userId) return;

	const now = await readLocal();
	const merge = (kind: LabelKind) => mergeLabels(labels.filter((l) => l.kind === kind), sent[kind], now[kind]);
	const categories = merge('CATEGORY');
	const methods = merge('METHOD');
	const details = merge('METHOD_DETAIL');

	await applyNames(categories.apply, db.getCategories, db.addCategory, db.deleteCategory);
	await applyNames(methods.apply, db.getAccounts, db.addAccount, db.deleteAccount);
	applyDetails(details.apply);

	await (await openSnapshots()).put('snapshots', { CATEGORY: categories.snapshot, METHOD: methods.snapshot }, userId);
	localStorage.setItem(detailKey(userId), JSON.stringify(details.snapshot));

	if (categories.apply.length || methods.apply.length) {
		const { useBudgetStore } = await import('../stores/budgetStore');
		await useBudgetStore.getState().loadCategories();
		await useBudgetStore.getState().loadAccounts();
	}
}

let queue: Promise<void> = Promise.resolve();

/** Sends this device's changes and takes in the others'. Runs one at a time. */
export function syncLabels({ pull = true } = {}): Promise<void> {
	const run = queue.then(() => runSync(pull));
	queue = run.catch(() => {});
	return run;
}

let timer: ReturnType<typeof setTimeout> | undefined;

/** Call after a name is added, removed or edited here. A failure is retried by the next full sync. */
export function scheduleLabelSync(): void {
	clearTimeout(timer);
	timer = setTimeout(() => {
		syncLabels({ pull: false }).catch((err) => console.warn('[labelSync] Upload skipped:', err));
	}, 1000);
}

usePaymentMethodStore.subscribe?.(scheduleLabelSync);
