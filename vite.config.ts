import { execSync } from 'node:child_process';
import { copyFile } from 'node:fs/promises';
import { join } from 'node:path';
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  root: 'frontend',
  publicDir: '../public',
  plugins: [
    react(),
    {
      name: 'simpress-build',
      apply: 'serve',
      config: (_, { isPreview }): void => {
        if (!isPreview) {
          execSync('./simpress build', { stdio: 'inherit' });
        }
      },
    },
    {
      name: 'frontend-fallback',
      writeBundle: async ({ dir = '' }): Promise<void> => {
        await copyFile(join(dir, 'index.html'), join(dir, '404.html'));
      },
    },
  ],
  css: {
    lightningcss: {
      drafts: {
        scrollNavigationControls: true,
      },
    },
  },
  build: {
    outDir: '../public',
    emptyOutDir: false,
    copyPublicDir: false,
    reportCompressedSize: false,
    rolldownOptions: {
      output: {
        codeSplitting: {
          groups: [
            {
              name: 'vendor',
              test: /node_modules/,
            },
            {
              name: 'react',
              test: /node_modules[\\/]react/,
              priority: 1,
            },
          ],
        },
        strictExecutionOrder: true,
        hashCharacters: 'base36',
        chunkFileNames: 'js/[hash:16].js',
        entryFileNames: 'js/app-[hash:16].js',
        assetFileNames: (info): string => {
          return info.names.some((name) => name.endsWith('.css')) ? 'css/app-[hash][extname]' : 'assets/[name]-[hash][extname]';
        },
      },
    },
  },
});
