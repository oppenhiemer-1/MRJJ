import { defineConfig } from 'vitest/config';

// API suites share TEST_DATABASE_URL and truncate it in setup, so test files must not run in parallel.
export default defineConfig({ test: { fileParallelism: false } });
