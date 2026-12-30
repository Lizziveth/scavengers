import { Rombo } from './Rombo.tsx'
import './Interruptor.css'
type Props = {
  /** Qué enciende. Lo oye quien usa un lector de pantalla */
  nombre: string
  encendido: boolean
  cambia: (encendido: boolean) => void
  apagado?: boolean
}
export function Interruptor({ nombre, encendido, cambia, apagado }: Props) {
  return (
    <button
      type="button"
      role="switch"
      className="interruptor"
      aria-label={nombre}
      aria-checked={encendido}
      disabled={apagado}
      onClick={() => cambia(!encendido)}
    >
      <Rombo lado={16} color="currentColor" />
    </button>
  )
}
