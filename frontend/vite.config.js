import { defineConfig } from 'vite'
import { svelte } from '@sveltejs/vite-plugin-svelte'

const apiPort = process.env.API_PORT || '8000'

export default defineConfig({
  plugins: [svelte()],
  server: {
    host: '127.0.0.1',
    port: Number(process.env.PORT) || 5173,
    strictPort: true,
    proxy: {
      '/api': {
        target: `http://127.0.0.1:${apiPort}`,
        rewrite: p => p.replace(/^\/api/, '')
      }
    }
  }
})
