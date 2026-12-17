import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig(({ command }) => {
  // Use relative asset paths (./) for standard production builds so the app
  // runs cleanly from any AWS S3 bucket root, S3 prefix/subfolder, or CloudFront origin.
  const base =
    process.env.VITE_BASE_PATH ??
    (process.env.GITHUB_ACTIONS
      ? '/A-web-based-Hanok-simulator-game/'
      : command === 'build'
        ? './'
        : '/');

  return {
    base,
    plugins: [react()],
    server: {
      port: 3000,
      host: '0.0.0.0',
    },
    build: {
      outDir: 'dist',
      assetsDir: 'assets',
      emptyOutDir: true,
      chunkSizeWarningLimit: 3200,
      rolldownOptions: {
        output: {
          manualChunks(id) {
            if (id.includes('node_modules')) {
              return 'vendor';
            }
            if (id.includes('joseonHouseTiles') || id.includes('modernSeoulTiles')) {
              return 'tile-assets';
            }
            if (id.includes('koreaSatelliteTerrain') || id.includes('koreaMapI18n') || id.includes('koreaModernMapData')) {
              return 'korea-atlas-data';
            }
          },
        },
      },
    },
  };
});
