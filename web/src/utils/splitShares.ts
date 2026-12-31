import type { SplitExpense } from '../types/split';

/**
 * What each person in `split.splitAmong` owes, in paise and in the same order.
 * Uses the saved amounts when we have them (custom splits); older cached and guest records
 * have none, so those fall back to an equal split with leftover paise going to the first people.
 */
export function getSharesPaise(split: Pick<SplitExpense, 'amount' | 'splitAmong' | 'splitAmounts'>): number[] {
	const count = split.splitAmong?.length ?? 0;
	if (count === 0) return [];
	if (split.splitAmounts?.length === count) return split.splitAmounts.map((a) => Math.round(a * 100));

	const total = Math.round(split.amount * 100);
	const base = Math.floor(total / count);
	const extra = total - base * count;
	return split.splitAmong.map((_, i) => base + (i < extra ? 1 : 0));
}

/** What the others still owe the payer on one expense. A settled share is no longer lent. */
export function openLent(splits: { userId: string; amount: string | number; isPaid?: boolean }[], payerId: string): number {
	const paise = splits
		.filter((s) => s.userId !== payerId && !s.isPaid)
		.reduce((sum, s) => sum + Math.round(Number(s.amount) * 100 || 0), 0);
	return paise / 100;
}
