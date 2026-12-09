import { defineConfig } from 'vitest/config';

// Les tests partagent les mêmes émulateurs Firebase : un fichier à la fois.
export default defineConfig({
  test: {
    include: ['test/**/*.test.ts'],
    fileParallelism: false,
    testTimeout: 20000,
    hookTimeout: 20000,
  },
});
