import { defineConfig } from 'vitest/config';

// Separate from vite.config.ts so tests do not load the PWA plugin.
export default defineConfig({
	test: {
		environment: 'node',
		// The first test in a file can spend 4s+ loading modules that the stores import on demand
		testTimeout: 20000,
		include: ['src/**/*.test.ts'],
	},
});
