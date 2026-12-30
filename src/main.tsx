import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { RouterProvider } from 'react-router'
import './estilos/base.css'
import { ProveedorDeSesion } from './lib/ProveedorDeSesion.tsx'
import { rutas } from './rutas.tsx'
createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <ProveedorDeSesion>
      <RouterProvider router={rutas} />
    </ProveedorDeSesion>
  </StrictMode>,
)
