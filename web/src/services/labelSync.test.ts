import { describe, expect, it, vi } from 'vitest';
import { detailEntries, diffLabels, mergeLabels, nameEntries } from './labelSync';
import type { PaymentMethod } from '../stores/paymentMethodStore';

// The stores behind labelSync read localStorage as they load
vi.hoisted(() => {
	vi.stubGlobal('localStorage', { getItem: () => null, setItem: () => {}, removeItem: () => {} });
});

const method = (over: Partial<PaymentMethod> = {}): PaymentMethod => ({
	id: 'm1', name: 'HDFC', kind: 'UPI', linkedAccountIds: [], transactionAccounts: ['HDFC'], createdAt: 1, ...over,
});

describe('labelSync', () => {
	it('first upload sends only what differs from a fresh install, without overriding', () => {
		const local = nameEntries(['GPay', 'Cash', 'HDFC UPI']); // "Card" was removed
		expect(diffLabels('METHOD', local, null, ['GPay', 'Cash', 'Card'])).toEqual([
			{ kind: 'METHOD', name: 'HDFC UPI', details: undefined, ifAbsent: true },
			{ kind: 'METHOD', name: 'Card', deleted: true, ifAbsent: true },
		]);
	});

	it('later sends additions and removals only', () => {
		const changes = diffLabels('CATEGORY', nameEntries(['Food', 'Pets']), nameEntries(['Food', 'Travel']));
		expect(changes.map((c) => [c.name, !!c.deleted])).toEqual([['Pets', false], ['Travel', true]]);
		expect(diffLabels('CATEGORY', nameEntries(['Food']), nameEntries(['food']))).toEqual([]);
	});

	it('sends an edited method, and never overrides with one the app made itself', () => {
		const before = detailEntries([method()]);
		expect(diffLabels('METHOD_DETAIL', detailEntries([method({ note: 'x' })]), before)).toHaveLength(1);
		expect(diffLabels('METHOD_DETAIL', before, {})[0].ifAbsent).toBe(true);
	});

	it('takes in what other devices did', () => {
		const sent = nameEntries(['Food', 'Travel']);
		const { apply, snapshot } = mergeLabels(
			[
				{ kind: 'CATEGORY', name: 'Pets', deleted: false },
				{ kind: 'CATEGORY', name: 'Travel', deleted: true },
			],
			sent,
			sent,
		);
		expect(apply.map((r) => r.name)).toEqual(['Pets', 'Travel']);
		expect(Object.keys(snapshot)).toEqual(['food', 'pets']);
	});

	it('leaves alone a name edited while the request was on its way', () => {
		const sent = nameEntries(['Food']);
		const { apply, snapshot } = mergeLabels([{ kind: 'CATEGORY', name: 'Food', deleted: false }], sent, {});
		expect(apply).toEqual([]);
		// Still in the snapshot, so the removal is sent next time
		expect(diffLabels('CATEGORY', {}, snapshot)).toEqual([{ kind: 'CATEGORY', name: 'Food', deleted: true }]);
	});

	it('does not see a change when the server only reordered the details', () => {
		const sent = detailEntries([method({ linkedAccountIds: ['a', 'b'], linkDates: { b: '2026-01-02', a: '2026-01-01' } })]);
		const row = {
			kind: 'METHOD_DETAIL' as const,
			name: 'HDFC',
			deleted: false,
			details: { createdAt: 1, linkDates: { a: '2026-01-01', b: '2026-01-02' }, transactionAccounts: ['HDFC'], linkedAccountIds: ['a', 'b'], kind: 'UPI' as const, id: 'm1' },
		};
		expect(mergeLabels([row], sent, sent).apply).toEqual([]);
	});
});
