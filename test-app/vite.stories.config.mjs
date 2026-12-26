import { globSync } from 'node:fs';
import { ember, extensions } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';
import { defineConfig } from 'vite';

// Builds what the stories' "Open in StackBlitz" buttons open: apps like this
// one, each with a story as its template. The addon's `generate:stackblitz`
// writes them.
export default defineConfig({
  plugins: [ember(), babel({ babelHelpers: 'inline', extensions })],
  build: {
    write: false,
    rollupOptions: { input: globSync('stories/*/index.html') },
  },
});
