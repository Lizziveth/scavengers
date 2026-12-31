import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { RouterProvider } from 'react-router'
import { SWRConfig } from 'swr'
import './estilos/base.css'
import { ProveedorDeSesion } from './lib/ProveedorDeSesion.tsx'
import { rutas } from './rutas.tsx'
// Hay una versión nueva y los archivos de esta ya no están: se recarga, una vez
window.addEventListener('vite:preloadError', () => {
  const antes = Number(sessionStorage.getItem('recargada') ?? 0)
  if (Date.now() - antes < 10_000) return
  sessionStorage.setItem('recargada', String(Date.now()))
  location.reload()
})
createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <SWRConfig value={{ revalidateOnFocus: false }}>
      <ProveedorDeSesion>
        <RouterProvider router={rutas} />
      </ProveedorDeSesion>
    </SWRConfig>
  </StrictMode>,
)
