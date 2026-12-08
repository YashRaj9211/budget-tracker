import { useEffect } from 'react';

// Several overlays can be open at once (a sheet plus a picker on top of it), so the lock is
// reference counted: the page unlocks only when the last overlay closes.
let locks = 0;
let savedScrollY = 0;
let saved: { position: string; top: string; left: string; right: string; width: string; overflow: string } | null = null;

function lock() {
	if (locks++ > 0) return;
	const b = document.body.style;
	savedScrollY = window.scrollY;
	saved = { position: b.position, top: b.top, left: b.left, right: b.right, width: b.width, overflow: b.overflow };
	// `overflow: hidden` alone is ignored by iOS Safari for touch scrolling. Pinning the body
	// with position: fixed freezes the page everywhere, and we restore the scroll offset after.
	b.position = 'fixed';
	b.top = `-${savedScrollY}px`;
	b.left = '0';
	b.right = '0';
	b.width = '100%';
	b.overflow = 'hidden';
}

function unlock() {
	if (--locks > 0 || !saved) return;
	locks = 0;
	const b = document.body.style;
	b.position = saved.position;
	b.top = saved.top;
	b.left = saved.left;
	b.right = saved.right;
	b.width = saved.width;
	b.overflow = saved.overflow;
	saved = null;
	window.scrollTo(0, savedScrollY);
}

/** Stops the page behind an open sheet/modal from scrolling. */
export function useScrollLock(active: boolean): void {
	useEffect(() => {
		if (!active) return;
		lock();
		return unlock;
	}, [active]);
}
