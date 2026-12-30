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
  const { perfil } = useQuien()
  const { pathname } = useLocation()
  const [abierta, setAbierta] = useState(false)
  const cierra = () => setAbierta(false)
  return (
    <header className="menu margen">
      <Link to="/" className="marca" aria-label="Scavengers, inicio">
        <span className="t-logo">Scavengers</span>
        <Icono nombre="latido" color="var(--runa)" />
      </Link>
      <nav aria-label="Principal">
        {ENLACES.map(([a, texto]) => (
          <NavLink key={a} to={a} end={a === '/'}>
            <span>{texto}</span>
            <Rombo color="var(--runa)" />
          </NavLink>
        ))}
      </nav>
      <Fila g={16}>
        <Buscador />
        <ColorDeLaPagina />
        <Boton bajo aria-haspopup="dialog" onClick={() => setAbierta(true)}>
          {pathname.startsWith('/panel') ? 'Panel GM' : 'Acceso'}
        </Boton>
      </Fila>
      {abierta && !perfil && <Acceso cierra={cierra} />}
      {abierta && perfil && <TuCuenta perfil={perfil} cierra={cierra} />}
    </header>
  )
}
