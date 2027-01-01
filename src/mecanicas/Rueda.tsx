import type { CSSProperties } from 'react'
import { danoDe, ELEMENTOS, nombreDeElemento, type Dano } from '../lib/elementos.ts'
import { Elemento } from '../piezas/Elemento.tsx'
import { DICE } from './danos.ts'
import './Rueda.css'
type Props = {
  elegido: string
  elige: (elemento: string) => void
  /** Si no, lo que recibe de los demás */
  ataca: boolean
}
/** Dónde cae cada uno, en % del lado. El primero, arriba */
const sitio = (i: number, radio: number) => {
  const giro = (i / ELEMENTOS.length) * 2 * Math.PI
  return { x: 50 + radio * Math.sin(giro), y: 50 - radio * Math.cos(giro) }
}
const en = (i: number, radio: number): CSSProperties => {
  const { x, y } = sitio(i, radio)
  return { left: `${x}%`, top: `${y}%` }
}
const CLASE: Record<Dano, string> = { '2': 'doble', '½': 'mitad', '·': '', '-': 'nada' }
/** El elegido en medio y los demás alrededor: se adelantan los que cambian algo */
export function Rueda({ elegido, elige, ataca }: Props) {
  const danos = ELEMENTOS.map((e) => (ataca ? danoDe(elegido, e) : danoDe(e, elegido)))
  return (
    <div className="rueda" role="group" aria-label="Elige un elemento">
      <svg viewBox="0 0 100 100" aria-hidden="true">
        <circle cx="50" cy="50" r="43" />
        <circle cx="50" cy="50" r="18.5" className="centro" />
        {danos.map((d, i) => {
          if (d !== '2') return null
          const [a, b] = [sitio(i, 19.5), sitio(i, 28.5)]
          return <line key={i} x1={a.x} y1={a.y} x2={b.x} y2={b.y} />
        })}
      </svg>
      <div className="en-medio">
        <Elemento key={elegido} clave={elegido} lado={176} />
      </div>
      {ELEMENTOS.map((e, i) => {
        const nombre = nombreDeElemento(e)
        const d = danos[i]
        return (
          <button
            key={e}
            type="button"
            className={CLASE[d]}
            style={en(i, 43)}
            aria-pressed={e === elegido}
            aria-label={d === '·' ? nombre : `${nombre}, ${DICE[d].corto}`}
            onClick={() => elige(e)}
          >
            <Elemento clave={e} lado={56} />
            <span>{nombre}</span>
          </button>
        )
      })}
      {danos.map(
        (d, i) =>
          d !== '·' && (
            <b
              key={i}
              className={`cuanto-dano ${CLASE[d]}`}
              style={en(i, 32)}
              aria-hidden
            >
              {DICE[d].signo}
            </b>
          ),
      )}
    </div>
  )
}
