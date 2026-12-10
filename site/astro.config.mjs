// @ts-check
import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://edgonzalezg.github.io',
  base: '/vigil',
  prefetch: { prefetchAll: true },
  devToolbar: { enabled: false },
});
