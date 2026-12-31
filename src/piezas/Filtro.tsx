import type { ReactNode } from 'react'
import { Fila } from './Caja.tsx'
import './Filtro.css'
type Props = { activo?: boolean; alPulsar: () => void; children: ReactNode }
export function Filtro({ activo, alPulsar, children }: Props) {
  return (
    <button type="button" className="filtro" aria-pressed={activo} onClick={alPulsar}>
      {children}
    </button>
  )
}
type PropsFiltros<T extends string> = {
  /** Qué se filtra. Lo oye quien usa un lector de pantalla */
  nombre: string
  opciones: Record<T, string>
  elegido: T
  elige: (cual: T) => void
}
/** Una fila de filtros de los que solo hay uno activo */
export function Filtros<T extends string>(p: PropsFiltros<T>) {
  return (
    <Fila g={8} role="group" aria-label={p.nombre} style={{ flexWrap: 'wrap' }}>
      {(Object.entries(p.opciones) as [T, string][]).map(([cual, texto]) => (
        <Filtro key={cual} activo={cual === p.elegido} alPulsar={() => p.elige(cual)}>
          {texto}
        </Filtro>
      ))}
    </Fila>
  )
}
