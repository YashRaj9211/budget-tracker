import { useEffect, useState } from 'react';

/**
 * How many pixels of the page the on-screen keyboard is covering (0 when it is closed).
 * Phones slide the keyboard over fixed elements instead of resizing the page.
 */
export function useKeyboardInset(active: boolean): number {
	const [inset, setInset] = useState(0);

	useEffect(() => {
		const viewport = window.visualViewport;
		if (!active || !viewport) return;
		const update = () => {
			const zoomed = viewport.scale > 1.01; // pinch zoom also shrinks the visual viewport
			const covered = window.innerHeight - viewport.height - viewport.offsetTop;
			setInset(zoomed || covered < 1 ? 0 : Math.round(covered));
		};
		viewport.addEventListener('resize', update);
		viewport.addEventListener('scroll', update);
		return () => {
			viewport.removeEventListener('resize', update);
			viewport.removeEventListener('scroll', update);
			setInset(0);
		};
	}, [active]);

	return inset;
}
