import { NavLink } from 'react-router'
import './Pestanas.css'
/** Dirección y texto de cada pestaña */
export type Pestana = readonly [a: string, texto: string]
type Props = { nombre: string; pestanas: readonly Pestana[]; exactas?: boolean }
export function Pestanas({ nombre, pestanas, exactas }: Props) {
  return (
    <nav className="pestanas" aria-label={nombre}>
      {pestanas.map(([a, texto], i) => (
        <NavLink key={a} to={a} end={exactas || i === 0}>
          {texto}
        </NavLink>
      ))}
    </nav>
  )
}
