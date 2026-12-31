import { describe, it, expect, beforeEach, vi } from 'vitest';
import { readSince, saveCursor, clearCursors } from './syncCursor';

const storage = new Map<string, string>();
globalThis.localStorage = {
	getItem: (k: string) => storage.get(k) ?? null,
	setItem: (k: string, v: string) => void storage.set(k, v),
	removeItem: (k: string) => void storage.delete(k),
	clear: () => storage.clear(),
	key: (i: number) => [...storage.keys()][i] ?? null,
	get length() {
		return storage.size;
	},
};

describe('sync cursor', () => {
	beforeEach(() => storage.clear());

	it('asks for everything first, then for what changed', () => {
		expect(readSince('expenses', 'u1', true)).toBe('');
		saveCursor('expenses', 'u1', 'c1', true);
		expect(readSince('expenses', 'u1', true)).toBe('c1');
		expect(readSince('expenses', 'u2', true)).toBe('');
		expect(readSince('overview', 'u1', true)).toBe('');
	});

	it('asks for everything when the device holds nothing, after a day, and after clearing', () => {
		saveCursor('expenses', 'u1', 'c1', true);
		expect(readSince('expenses', 'u1', false)).toBe('');

		vi.useFakeTimers();
		vi.setSystemTime(Date.now() + 25 * 60 * 60 * 1000);
		expect(readSince('expenses', 'u1', true)).toBe('');
		vi.useRealTimers();

		clearCursors();
		expect(readSince('expenses', 'u1', true)).toBe('');
	});
});
