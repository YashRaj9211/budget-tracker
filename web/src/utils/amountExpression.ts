const OPERATOR = /[+\-*/]/;

/** True when the text is a sum ("120+45") rather than a plain number. */
export const isExpression = (text: string) => OPERATOR.test(text);

/**
 * Reads what was typed in the amount box: "250", "1,200" or a sum like "120+45*2".
 * An unfinished sum ("120+45+") counts what is there so far. Returns null unless the
 * result is a positive amount, rounded to paise.
 */
export function parseAmount(text: string): number | null {
	const clean = text.replace(/[,\s₹]/g, '').replace(/[+\-*/]+$/, '');
	if (!/^(\d+\.?\d*|\.\d+)([+\-*/](\d+\.?\d*|\.\d+))*$/.test(clean)) return null;

	const numbers = clean.split(OPERATOR).map(Number);
	const operators = clean.match(/[+\-*/]/g) ?? [];

	// × and ÷ bind tighter: fold them into terms, then add the terms up
	const terms = [numbers[0]];
	operators.forEach((op, i) => {
		const n = numbers[i + 1];
		if (op === '*') terms[terms.length - 1] *= n;
		else if (op === '/') terms[terms.length - 1] /= n;
		else terms.push(op === '-' ? -n : n);
	});

	const result = Math.round(terms.reduce((a, b) => a + b, 0) * 100) / 100;
	return Number.isFinite(result) && result > 0 ? result : null;
}

/** Adds an operator to the end, replacing one that is already there. */
export function appendOperator(text: string, op: string): string {
	const base = text.replace(/[+\-*/\s]+$/, '');
	return base ? base + op : text;
}
