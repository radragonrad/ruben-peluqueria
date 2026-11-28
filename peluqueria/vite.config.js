import { fileURLToPath, URL } from 'node:url'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url))
    }
  },
  server: {
    proxy: {
      // Cuando en tu código pongas fetch('/backend/...')
      '/backend': {
        target: 'http://localhost/ruben-peluqueria/peluqueria', // La URL de tu Laragon
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/backend/, '/backend')
      },
      // Imágenes subidas (avatares, productos) que sirve Laragon
      '/uploads': {
        target: 'http://localhost/ruben-peluqueria/peluqueria',
        changeOrigin: true
      }
    }
  }
})