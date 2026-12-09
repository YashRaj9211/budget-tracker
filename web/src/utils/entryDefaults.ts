/**
 * Remembers what someone used last time (payment method, who they split with) so the
 * add form opens ready to save. Stored on the device, separately for each user.
 */
export interface EntryDefaults {
	account?: string;
	splitWith?: 'group' | 'friends';
	groupId?: string;
	/** Everyone included in the last friends split (user IDs, may include me). */
	friendIds?: string[];
}

const keyFor = (userId?: string) => `entry_defaults:${userId ?? 'guest'}`;

export function loadEntryDefaults(userId?: string): EntryDefaults {
	try {
		const saved = JSON.parse(localStorage.getItem(keyFor(userId)) ?? '{}');
		return saved && typeof saved === 'object' ? saved : {};
	} catch {
		return {};
	}
}

export function saveEntryDefaults(userId: string | undefined, changes: EntryDefaults): void {
	try {
		localStorage.setItem(keyFor(userId), JSON.stringify({ ...loadEntryDefaults(userId), ...changes }));
	} catch {
		// Storage full or blocked: the form still works, it just won't remember
	}
}
