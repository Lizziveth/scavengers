import type { ReactNode } from 'react'
import { Fila } from './Caja.tsx'
import { Esquinas } from './Esquinas.tsx'
import { Cerrar, Telon } from './Telon.tsx'
type Props = {
  titulo: string
  cierra: () => void
  ancho?: number
  className?: string
  children: ReactNode
}
export function Ventana(p: Props) {
  const { titulo, cierra, ancho = 480, className = '', children } = p
  return (
    <Telon titulo={titulo} cierra={cierra}>
      <div className={`ventana ${className}`} style={{ width: ancho }}>
        <Esquinas />
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">{titulo}</h2>
          <Cerrar cierra={cierra} />
        </Fila>
        {children}
      </div>
    </Telon>
  )
}
/** Los botones de abajo, a la derecha */
export function PieDeVentana({ children }: { children: ReactNode }) {
  return (
    <Fila g={8} reparte="flex-end" style={{ paddingTop: 8 }}>
      {children}
    </Fila>
  )
}
