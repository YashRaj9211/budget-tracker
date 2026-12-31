/**
 * Where each download got to, so that the next one asks only for what changed since.
 * A full download still happens once a day, in case a change was ever missed.
 */
const PREFIX = 'sync.cursor.';
const FULL_EVERY_MS = 24 * 60 * 60 * 1000;

export type CursorName = 'expenses' | 'overview';

interface Saved {
	cursor: string;
	fullAt: number;
}

const keyOf = (name: CursorName, userId: string) => `${PREFIX}${name}.${userId}`;

function load(name: CursorName, userId: string): Saved | null {
	try {
		return JSON.parse(localStorage.getItem(keyOf(name, userId)) ?? 'null') as Saved | null;
	} catch {
		return null;
	}
}

/**
 * What to send as `since`; empty asks for everything. `hasCache` is false when this device
 * holds no downloaded records, e.g. the browser dropped its database but kept this note.
 */
export function readSince(name: CursorName, userId: string, hasCache: boolean): string {
	const saved = load(name, userId);
	if (!hasCache || !saved || Date.now() - saved.fullAt > FULL_EVERY_MS) return '';
	return saved.cursor;
}

/** Call only after everything the answer held has been stored. */
export function saveCursor(name: CursorName, userId: string, cursor: string | undefined, wasFull: boolean): void {
	if (!cursor) return; // an older server: it always sends everything
	const fullAt = wasFull ? Date.now() : (load(name, userId)?.fullAt ?? 0);
	try {
		localStorage.setItem(keyOf(name, userId), JSON.stringify({ cursor, fullAt }));
	} catch {
		// Without the note the next download is simply a full one
	}
}

export function clearCursors(userId?: string): void {
	try {
		const keys = userId
			? [keyOf('expenses', userId), keyOf('overview', userId)]
			: Array.from({ length: localStorage.length }, (_, i) => localStorage.key(i)).filter((k): k is string => !!k?.startsWith(PREFIX));
		keys.forEach((k) => localStorage.removeItem(k));
	} catch {
		// Nothing to clear without storage
	}
}
