import { useState } from 'react'
import { Link, NavLink, useLocation } from 'react-router'
import { useQuien } from '../lib/quien.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Fila } from '../piezas/Caja.tsx'
import { Icono } from '../piezas/Icono.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import { Acceso } from './Acceso.tsx'
import { Buscador } from './Buscador.tsx'
import { ColorDeLaPagina } from './ColorDeLaPagina.tsx'
import { TuCuenta } from './TuCuenta.tsx'
import './Buscador.css'
import './Menu.css'
const ENLACES = [
  ['/', 'Inicio'],
  ['/personajes', 'Personajes'],
  ['/historia', 'Historia'],
  ['/mecanicas', 'Mecánicas'],
]
export function Menu() {
  const { perfil, estado } = useQuien()
  const { pathname } = useLocation()
  const [abierta, setAbierta] = useState(false)
  const [desplegado, setDesplegado] = useState(false)

  const cierra = () => setAbierta(false)
  const enCronica = pathname.startsWith('/cronica/')
  return (
    <header className="menu margen">
      <Link to="/" className="marca" aria-label="Scavengers, inicio">
        <span className="t-logo">Scavengers</span>
        <Icono nombre="latido" color="var(--runa)" />
      </Link>
      <Boton
        bajo
        className="abre-menu"
        aria-expanded={desplegado}
        aria-controls="principal"
        onClick={() => setDesplegado(!desplegado)}
      >
        {desplegado ? 'Cerrar' : 'Menú'}
      </Boton>
      <nav
        id="principal"
        aria-label="Principal"
        className={desplegado ? 'desplegado' : ''}
        onKeyDown={(e) => e.key === 'Escape' && setDesplegado(false)}
      >
        {ENLACES.map(([a, texto]) => (
          <NavLink
            key={a}
            to={a}
            end={a === '/'}
            // Una entrada de la Crónica es parte de Inicio
            className={({ isActive }) =>
              isActive || (a === '/' && enCronica) ? 'active' : ''
            }
            onClick={() => setDesplegado(false)}
          >
            <span>{texto}</span>
            <Rombo color="var(--runa)" />
          </NavLink>
        ))}
      </nav>
      <Fila g={16}>
        <Buscador />
        <ColorDeLaPagina />
        <Boton
          bajo
          aria-haspopup="dialog"
          title={perfil ? `Tu cuenta, ${perfil.nombre}` : undefined}
          onClick={() => setAbierta(true)}
        >
          <span className="quien-entro">
            {perfil?.nombre || (estado === 'cargando' ? '…' : 'Acceso')}
          </span>
        </Boton>
      </Fila>
      {abierta && !perfil && <Acceso cierra={cierra} />}
      {abierta && perfil && <TuCuenta perfil={perfil} cierra={cierra} />}
    </header>
  )
}
