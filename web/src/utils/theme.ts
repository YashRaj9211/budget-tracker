import { useSyncExternalStore } from 'react';

export type ThemePref = 'system' | 'light' | 'dark';

const KEY = 'theme';
const listeners = new Set<() => void>();
const media = () => window.matchMedia('(prefers-color-scheme: dark)');

export function getThemePref(): ThemePref {
	const v = localStorage.getItem(KEY);
	return v === 'light' || v === 'dark' ? v : 'system';
}

export function resolveTheme(pref: ThemePref = getThemePref()): 'light' | 'dark' {
	return pref === 'system' ? (media().matches ? 'dark' : 'light') : pref;
}

export function applyTheme(pref: ThemePref = getThemePref()) {
	const resolved = resolveTheme(pref);
	const root = document.documentElement;
	root.classList.toggle('dark', resolved === 'dark');
	root.style.colorScheme = resolved;
	document
		.querySelector('meta[name="theme-color"]')
		?.setAttribute('content', resolved === 'dark' ? '#0F120F' : '#000000');
}

export function setThemePref(pref: ThemePref) {
	if (pref === 'system') localStorage.removeItem(KEY);
	else localStorage.setItem(KEY, pref);
	applyTheme(pref);
	listeners.forEach((l) => l());
}

export function initTheme() {
	applyTheme();
	media().addEventListener('change', () => {
		if (getThemePref() === 'system') {
			applyTheme();
			listeners.forEach((l) => l());
		}
	});
}

export function useThemePref(): [ThemePref, (p: ThemePref) => void] {
	const pref = useSyncExternalStore(
		(cb) => {
			listeners.add(cb);
			return () => listeners.delete(cb);
		},
		getThemePref,
	);
	return [pref, setThemePref];
}
