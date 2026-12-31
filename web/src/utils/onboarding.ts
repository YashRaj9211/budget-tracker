import { format, addDays, parseISO } from 'date-fns';
import type { Budget } from '../types';

/** Length of the budget made in the intro, the same default as the budget form. */
export const BUDGET_DAYS = 30;
export const DEFAULT_AMOUNT = 15000;
export const MAX_AMOUNT = 10000000;

/** Slider stops: small steps for small budgets, bigger ones further up. */
export const AMOUNT_STOPS: number[] = [
	...range(1000, 10000, 500),
	...range(10000, 30000, 1000),
	...range(30000, 50000, 2500),
	...range(50000, 100000, 5000),
	100000,
];

function range(from: number, to: number, step: number): number[] {
	const out: number[] = [];
	for (let v = from; v < to; v += step) out.push(v);
	return out;
}

/** The slider stop closest to a typed amount. */
export function nearestStop(amount: number): number {
	let best = 0;
	AMOUNT_STOPS.forEach((stop, i) => {
		if (Math.abs(stop - amount) < Math.abs(AMOUNT_STOPS[best] - amount)) best = i;
	});
	return best;
}

export const formatRupees = (value: number) => `₹${Math.round(value).toLocaleString('en-IN')}`;

/** What day one allows, and what day two allows after spending `spent` on day one (see useDailyBudget). */
export function allowanceAfter(total: number, spent: number): { today: number; left: number; tomorrow: number } {
	const today = total / BUDGET_DAYS;
	return {
		today,
		left: today - spent,
		tomorrow: Math.max(0, (total - spent) / (BUDGET_DAYS - 1)),
	};
}

/** "Meera", "Meera and Kabir", "Meera, Kabir and Zoya". */
export function joinNames(names: string[]): string {
	if (names.length < 2) return names[0] ?? '';
	return `${names.slice(0, -1).join(', ')} and ${names[names.length - 1]}`;
}

export function starterBudget(amount: number, today: string, id: string): Budget {
	return {
		id,
		startDate: today,
		endDate: format(addDays(parseISO(today), BUDGET_DAYS - 1), 'yyyy-MM-dd'),
		totalLimit: amount,
		alertThreshold: 80,
	};
}

// ── Kept on the device: whether the intro was seen, and the amount waiting for an account ──

const SEEN_KEY = 'divvit_intro_seen';
const AMOUNT_KEY = 'divvit_starter_budget';

export function isIntroSeen(): boolean {
	try {
		return localStorage.getItem(SEEN_KEY) === 'true';
	} catch {
		return true; // without storage the intro would come back on every visit
	}
}

export function markIntroSeen(): void {
	try {
		localStorage.setItem(SEEN_KEY, 'true');
	} catch {
		/* storage unavailable */
	}
}

export function readStarterAmount(): number | null {
	try {
		const amount = Number(localStorage.getItem(AMOUNT_KEY));
		return Number.isFinite(amount) && amount > 0 && amount <= MAX_AMOUNT ? amount : null;
	} catch {
		return null;
	}
}

export function keepStarterAmount(amount: number): void {
	try {
		localStorage.setItem(AMOUNT_KEY, String(amount));
	} catch {
		/* storage unavailable */
	}
}

export function clearStarterAmount(): void {
	try {
		localStorage.removeItem(AMOUNT_KEY);
	} catch {
		/* storage unavailable */
	}
}
