import { defineConfig } from '@playwright/test'
export default defineConfig({
  testDir: 'navegador',
  use: {
    baseURL: 'http://localhost:5173',
    channel: 'chrome',
    locale: 'es-ES',
    screenshot: 'only-on-failure',
  },
  webServer: {
    command: 'npm run dev',
    url: 'http://localhost:5173',
    reuseExistingServer: true,
  },
})
