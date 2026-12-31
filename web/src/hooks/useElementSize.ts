import { useLayoutEffect, useRef, useState } from 'react';

/** The element's inner size, kept up to date. */
export function useElementSize<T extends HTMLElement>(initial: { w: number; h: number }) {
	const ref = useRef<T>(null);
	const [size, setSize] = useState(initial);
	useLayoutEffect(() => {
		const el = ref.current;
		if (!el) return;
		const measure = () => setSize({ w: el.clientWidth, h: el.clientHeight });
		measure();
		const observer = new ResizeObserver(measure);
		observer.observe(el);
		return () => observer.disconnect();
	}, []);
	return [ref, size] as const;
}
