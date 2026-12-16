import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  // Load env vars (from .env and from the host, e.g. Vercel) without the VITE_ prefix filter.
  const env = loadEnv(mode, process.cwd(), '')
  // BACKEND_URL can be set on hosts that don't allow the VITE_ name; VITE_BACKEND_URL still works locally.
  const backendUrl = env.BACKEND_URL || env.VITE_BACKEND_URL

  return {
    plugins: [react()],
    // Makes import.meta.env.VITE_BACKEND_URL (used in src/api.js) resolve to the value above at build time.
    define: backendUrl
      ? { 'import.meta.env.VITE_BACKEND_URL': JSON.stringify(backendUrl) }
      : {},
  }
})
