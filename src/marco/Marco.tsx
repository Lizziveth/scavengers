import { Outlet, ScrollRestoration } from 'react-router'
import { ProveedorDeAvisos } from '../piezas/ProveedorDeAvisos.tsx'
import { Franja } from './Franja.tsx'
import { Menu } from './Menu.tsx'
import { Pie } from './Pie.tsx'
import './Marco.css'
export function Marco() {
  return (
    <ProveedorDeAvisos>
      <a href="#contenido" className="saltar">
        Saltar al contenido
      </a>
      <div className="marco">
        <Menu />
        <main id="contenido" tabIndex={-1}>
          <Outlet />
        </main>
        <Pie />
      </div>
      <Franja />
      {/* Una dirección escrita a mano empieza siempre arriba */}
      <ScrollRestoration
        getKey={({ key, pathname }) => (key === 'default' ? pathname : key)}
      />
    </ProveedorDeAvisos>
  )
}
