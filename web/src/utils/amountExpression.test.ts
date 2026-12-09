import { describe, it, expect } from 'vitest';
import { appendOperator, parseAmount } from './amountExpression';

describe('parseAmount', () => {
	it('reads plain numbers', () => {
		expect(parseAmount('250')).toBe(250);
		expect(parseAmount('1,200.50')).toBe(1200.5);
	});

	it('does sums with the usual precedence', () => {
		expect(parseAmount('120+45*2')).toBe(210);
		expect(parseAmount('100-30/3')).toBe(90);
		expect(parseAmount('100/3')).toBe(33.33);
	});

	it('counts an unfinished sum up to the last number', () => {
		expect(parseAmount('120+45+')).toBe(165);
	});

	it('rejects anything that is not a positive amount', () => {
		for (const bad of ['', '0', 'abc', '10-20', '5/0', '1.2.3', '+']) expect(parseAmount(bad)).toBeNull();
	});
});

describe('appendOperator', () => {
	it('adds or replaces the trailing operator', () => {
		expect(appendOperator('120', '+')).toBe('120+');
		expect(appendOperator('120+', '*')).toBe('120*');
		expect(appendOperator('', '+')).toBe('');
	});
});
