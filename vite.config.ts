import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  root: 'frontend',
  plugins: [
    react(),
  ],
  build: {
    outDir: '../public',
    emptyOutDir: false,
    copyPublicDir: false,
    rollupOptions: {
      output: {
        entryFileNames: 'js/app-[hash].js',
        assetFileNames: (info): string => {
          return info.names.some((name) => name.endsWith('.css')) ? 'css/app-[hash][extname]' : 'assets/[name]-[hash][extname]';
        },
      },
    },
  },
});
