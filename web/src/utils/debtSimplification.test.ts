import { describe, it, expect } from 'vitest';
import { calculateGroupBalances, toPaise } from './debtSimplification';
import type { SplitExpense } from '../types/split';

const base = { groupId: 'g', date: '2026-01-01', createdAt: 0 };

describe('toPaise', () => {
	it('avoids floating point drift', () => {
		expect(toPaise(0.1 + 0.2)).toBe(30);
		expect(toPaise('19.99')).toBe(1999);
		expect(toPaise('abc')).toBe(0);
	});
});

describe('calculateGroupBalances', () => {
	it('splits 100 between three people without losing a paisa', () => {
		const splits: SplitExpense[] = [
			{ ...base, id: '1', title: 'Dinner', amount: 100, paidBy: 'You', splitAmong: ['You', 'A', 'B'] },
		];
		const { memberBalances, debts } = calculateGroupBalances(['You', 'A', 'B'], splits);
		const total = memberBalances.reduce((sum, m) => sum + Math.round(m.netAmount * 100), 0);
		expect(total).toBe(0); // everything adds up to zero
		expect(memberBalances.find((m) => m.member === 'You')?.netAmount).toBe(66.66);
		expect(debts.reduce((sum, d) => sum + d.amount, 0)).toBeCloseTo(66.66, 2);
	});

	it('keeps two members with the same name separate when IDs are known', () => {
		const splits: SplitExpense[] = [
			{
				...base,
				id: '1',
				title: 'Taxi',
				amount: 100,
				paidBy: 'Sam',
				paidById: 'sam-1',
				splitAmong: ['Sam', 'Sam (2)'],
				splitAmongIds: ['sam-1', 'sam-2'],
			},
		];
		const { memberBalances } = calculateGroupBalances([], splits, { 'sam-1': 'Sam', 'sam-2': 'Sam (2)' });
		expect(memberBalances.find((m) => m.memberId === 'sam-1')?.netAmount).toBe(50);
		expect(memberBalances.find((m) => m.memberId === 'sam-2')?.netAmount).toBe(-50);
	});

	it('does not merge two different people who have the exact same name', () => {
		const splits: SplitExpense[] = [
			{
				...base,
				id: '1',
				title: 'Lunch',
				amount: 60,
				paidBy: 'Sam',
				paidById: 'a',
				splitAmong: ['Sam', 'Sam'],
				splitAmongIds: ['a', 'b'],
			},
		];
		const { memberBalances } = calculateGroupBalances([], splits);
		expect(memberBalances).toHaveLength(2);
	});

	it('a settlement cancels the debt', () => {
		const splits: SplitExpense[] = [
			{ ...base, id: '1', title: 'Trip', amount: 100, paidBy: 'You', splitAmong: ['A'] },
			{ ...base, id: '2', title: 'Settlement', amount: 100, paidBy: 'A', splitAmong: ['You'], isSettlement: true },
		];
		const { memberBalances, debts } = calculateGroupBalances(['You', 'A'], splits);
		expect(memberBalances.every((m) => m.netAmount === 0)).toBe(true);
		expect(debts).toHaveLength(0);
	});

	it('works with names only (guest mode)', () => {
		const splits: SplitExpense[] = [
			{ ...base, id: '1', title: 'Snacks', amount: 40, paidBy: 'A', splitAmong: ['You', 'A'] },
		];
		const { debts } = calculateGroupBalances(['You', 'A'], splits);
		expect(debts).toEqual([{ from: 'You', fromId: undefined, to: 'A', toId: undefined, amount: 20 }]);
	});
});

describe('calculateGroupBalances with simplify off', () => {
	// A paid 30 for A,B ; B paid 30 for B,C -> B owes A 15, C owes B 15
	const splits: SplitExpense[] = [
		{ ...base, id: '1', title: 'x', amount: 30, paidBy: 'A', splitAmong: ['A', 'B'] },
		{ ...base, id: '2', title: 'y', amount: 30, paidBy: 'B', splitAmong: ['B', 'C'] },
	];

	it('keeps debts between the people who shared each expense', () => {
		const { debts } = calculateGroupBalances(['A', 'B', 'C'], splits, undefined, false);
		expect(debts.map((d) => `${d.from}>${d.to}:${d.amount}`).sort()).toEqual(['B>A:15', 'C>B:15']);
	});

	it('simplifying cuts out the middle person', () => {
		const { debts } = calculateGroupBalances(['A', 'B', 'C'], splits, undefined, true);
		expect(debts.map((d) => `${d.from}>${d.to}:${d.amount}`)).toEqual(['C>A:15']);
	});

	it('nets opposite debts between the same two people', () => {
		const more: SplitExpense[] = [
			{ ...base, id: '1', title: 'x', amount: 40, paidBy: 'A', splitAmong: ['A', 'B'] },
			{ ...base, id: '2', title: 'y', amount: 10, paidBy: 'B', splitAmong: ['A', 'B'] },
		];
		const { debts } = calculateGroupBalances(['A', 'B'], more, undefined, false);
		expect(debts).toHaveLength(1);
		expect(debts[0]).toMatchObject({ from: 'B', to: 'A', amount: 15 });
	});
});

describe('settling one share on its own', () => {
	const dinner: SplitExpense = {
		...base, id: '1', title: 'Dinner', amount: 90, paidBy: 'You', splitAmong: ['You', 'A', 'B'],
	};
	const trip: SplitExpense = {
		...base, id: '2', title: 'Taxi', amount: 60, paidBy: 'You', splitAmong: ['You', 'A', 'B'],
	};

	it('drops only that person\'s share from that expense', () => {
		const settled = { ...dinner, splitPaid: [false, true, false] }; // A paid back their 30
		const { memberBalances } = calculateGroupBalances(['You', 'A', 'B'], [settled, trip]);
		const net = (m: string) => memberBalances.find((b) => b.member === m)?.netAmount;
		expect(net('A')).toBe(-20); // still owes the taxi share only
		expect(net('B')).toBe(-50); // untouched: 30 + 20
		expect(net('You')).toBe(70);
		const total = memberBalances.reduce((sum, m) => sum + Math.round(m.netAmount * 100), 0);
		expect(total).toBe(0);
	});

	it('leaves everything unchanged when nothing is settled', () => {
		const a = calculateGroupBalances(['You', 'A', 'B'], [dinner, trip]);
		const b = calculateGroupBalances(['You', 'A', 'B'], [{ ...dinner, splitPaid: [true, false, false] }, trip]);
		expect(b.memberBalances).toEqual(a.memberBalances); // the payer's own flag is ignored
	});

	it('clears the debt entirely once every share is settled', () => {
		const all = { ...dinner, splitPaid: [true, true, true] };
		const { debts } = calculateGroupBalances(['You', 'A', 'B'], [all]);
		expect(debts).toHaveLength(0);
	});
});

describe('custom split amounts', () => {
	const dinner: SplitExpense = {
		...base, id: '1', title: 'Dinner', amount: 1000, paidBy: 'You', splitAmong: ['You', 'A'], splitAmounts: [700, 300],
	};

	it('uses what each person really owes, not an equal split', () => {
		for (const simplify of [true, false]) {
			const { debts } = calculateGroupBalances(['You', 'A'], [dinner], undefined, simplify);
			expect(debts).toHaveLength(1);
			expect(debts[0]).toMatchObject({ from: 'A', to: 'You', amount: 300 });
		}
	});

	it('settling a custom share clears exactly that share', () => {
		const { debts, memberBalances } = calculateGroupBalances(['You', 'A'], [{ ...dinner, splitPaid: [true, true] }]);
		expect(debts).toHaveLength(0);
		expect(memberBalances.every((m) => m.netAmount === 0)).toBe(true);
	});
});
