import type { ReactNode } from 'react'
import { Fila } from './Caja.tsx'
import { Esquinas } from './Esquinas.tsx'
import { Cerrar, Telon } from './Telon.tsx'
type Props = {
  titulo: string
  /** Un dato al lado del título: 14 de 14 */
  nota?: string
  cierra: () => void
  ancho?: number
  /** Separación entre lo que hay dentro */
  g?: number
  /** Los botones, siempre abajo del todo */
  pie: ReactNode
  children: ReactNode
}
export function Panel({
  titulo,
  nota,
  cierra,
  ancho = 464,
  g = 16,
  pie,
  children,
}: Props) {
  return (
    <Telon titulo={titulo} cierra={cierra} lado>
      <div className="ventana panel" style={{ width: ancho, gap: g }}>
        <Esquinas />
        <Fila reparte="space-between">
          <Fila g={12} alinea="baseline">
            <h2 className="t-subtitulo">{titulo}</h2>
            {nota && <span className="suave">{nota}</span>}
          </Fila>
          <Cerrar cierra={cierra} />
        </Fila>
        {children}
        <Fila g={8} style={{ marginTop: 'auto' }}>
          {pie}
        </Fila>
      </div>
    </Telon>
  )
}
