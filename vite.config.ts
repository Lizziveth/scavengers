import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  build: {
    // Un solo archivo de estilos: así se cargan siempre en el mismo orden
    cssCodeSplit: false,
    rolldownOptions: {
      output: {
        codeSplitting: {
          // Las librerías cambian poco: en su archivo, no se descargan cada vez
          groups: [
            { name: 'react', test: /node_modules[\\/](react|scheduler|swr)/ },
            { name: 'supabase', test: /node_modules/ },
          ],
        },
      },
    },
  },
})
