import type { ReactNode } from 'react'
import { Columna } from './Caja.tsx'
import { Interruptor } from './Interruptor.tsx'
import './Condicion.css'
type Props = {
  nombre: string
  texto: string
  encendida: boolean
  /** Hecha por un jugador: lleva costura */
  propia?: boolean
  /** Qué pasa al encenderla. Sin esto, el control va en children */
  cambia?: (encendida: boolean) => void
  apagado?: boolean
  children?: ReactNode
}
export function Condicion(p: Props) {
  const clase = ['condicion', p.encendida && 'encendida', p.propia && 'propia']
  return (
    <div className={clase.filter(Boolean).join(' ')}>
      <Columna llena>
        <span className="t-boton">{p.nombre}</span>
        <span className="t-dato">{p.texto}</span>
      </Columna>
      {p.children ?? (
        <Interruptor
          nombre={p.nombre}
          encendido={p.encendida}
          cambia={p.cambia ?? (() => {})}
          apagado={p.apagado || !p.cambia}
        />
      )}
    </div>
  )
}
