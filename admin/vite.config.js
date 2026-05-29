import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  base: '/ecommerce-flutter-riverprod/',
  server: {
    port: 3000,
    proxy: {
      '/api': { target: 'http://localhost:5000', rewrite: (path) => path.replace(/^\/api/, '') },
    },
  },
});
