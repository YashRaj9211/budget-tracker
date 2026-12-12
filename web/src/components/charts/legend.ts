import { createElement } from 'react';
import { COLORS } from './palette';

/** Shared legend look: small dot in the series color, muted text. */
export const legendProps = {
	wrapperStyle: { fontSize: 11 },
	iconType: 'circle',
	iconSize: 8,
	// Keep the order the series are drawn in, not alphabetical.
	itemSorter: null,
	formatter: (value: string) => createElement('span', { style: { color: COLORS.axis } }, value),
} as const;
