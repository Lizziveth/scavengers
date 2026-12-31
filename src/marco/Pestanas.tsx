import { useEffect, useRef } from 'react'
import { NavLink, useLocation } from 'react-router'
import './Pestanas.css'
/** Dirección y texto de cada pestaña */
export type Pestana = readonly [a: string, texto: string]
type Props = { nombre: string; pestanas: readonly Pestana[]; exactas?: boolean }
export function Pestanas({ nombre, pestanas, exactas }: Props) {
  const { pathname } = useLocation()
  const fila = useRef<HTMLElement>(null)
  // Lleva la pestaña activa al centro. Si caben todas, no se mueve nada
  useEffect(() => {
    const activa = fila.current?.querySelector<HTMLElement>('.active')
    if (!fila.current || !activa) return
    const sobra = fila.current.clientWidth - activa.offsetWidth
    fila.current.scrollLeft = activa.offsetLeft - sobra / 2
  }, [pathname])
  return (
    <nav ref={fila} className="pestanas" aria-label={nombre}>
      {pestanas.map(([a, texto], i) => (
        <NavLink key={a} to={a} end={exactas || i === 0}>
          {texto}
        </NavLink>
      ))}
    </nav>
  )
}
