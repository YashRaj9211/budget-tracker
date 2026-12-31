import { describe, expect, it } from 'vitest';
import { AMOUNT_STOPS, allowanceAfter, joinNames, nearestStop, starterBudget } from './onboarding';

describe('onboarding', () => {
	it('has rising slider stops that include the default', () => {
		expect(AMOUNT_STOPS[0]).toBe(1000);
		expect(AMOUNT_STOPS.at(-1)).toBe(100000);
		expect(AMOUNT_STOPS).toContain(15000);
		expect(AMOUNT_STOPS.every((v, i) => i === 0 || v > AMOUNT_STOPS[i - 1])).toBe(true);
	});

	it('puts a typed amount at the closest stop', () => {
		expect(AMOUNT_STOPS[nearestStop(15100)]).toBe(15000);
		expect(AMOUNT_STOPS[nearestStop(9999999)]).toBe(100000);
		expect(AMOUNT_STOPS[nearestStop(1)]).toBe(1000);
	});

	it('rolls what is left today into tomorrow', () => {
		expect(allowanceAfter(15000, 0)).toEqual({ today: 500, left: 500, tomorrow: 15000 / 29 });
		const over = allowanceAfter(15000, 960);
		expect(over.left).toBe(-460);
		expect(Math.round(over.tomorrow)).toBe(484);
		expect(allowanceAfter(1000, 5000).tomorrow).toBe(0);
	});

	it('makes a 30-day budget that starts today, across a year end', () => {
		expect(starterBudget(15000, '2026-12-31', 'x')).toEqual({
			id: 'x',
			startDate: '2026-12-31',
			endDate: '2027-01-29',
			totalLimit: 15000,
			alertThreshold: 80,
		});
	});

	it('joins names', () => {
		expect(joinNames(['Meera'])).toBe('Meera');
		expect(joinNames(['Meera', 'Kabir', 'Zoya'])).toBe('Meera, Kabir and Zoya');
	});
});
