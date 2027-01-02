import { BONOS } from '../lib/hoja/equipo.ts'
import type { Bonos } from '../lib/hoja/tipos.ts'
import { Columna } from '../piezas/Caja.tsx'
import { Numero } from '../piezas/Numero.tsx'
import './RejillaDeBonos.css'
type Props = {
  bonos: Bonos
  cambia: (bonos: Bonos) => void
  /** Cómo se llama el SP en esa hoja */
  sp?: string
}
/** Lo que suma un objeto, con un hueco por estadística */
export function RejillaDeBonos({ bonos, cambia, sp = 'SP' }: Props) {
  return (
    <Columna g={8}>
      <h3 className="t-boton">Bonos</h3>
      <div className="rejilla-de-bonos">
        {BONOS.map((b) => {
          const v = bonos[b]
          const pone = (n: number | string) => {
            const { [b]: _antes, ...resto } = bonos
            cambia(n ? { ...resto, [b]: n } : resto)
          }
          return (
            <label key={b}>
              <span className="t-dato suave">{b === 'SP' ? sp : b}</span>
              {typeof v === 'string' ? (
                <input
                  className="hueco"
                  value={v}
                  onChange={(e) => pone(e.target.value)}
                />
              ) : (
                <Numero valor={typeof v === 'number' ? v : 0} cambia={pone} />
              )}
            </label>
          )
        })}
      </div>
    </Columna>
  )
}
