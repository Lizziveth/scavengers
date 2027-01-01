import { elementosDe, nombreDeElemento } from '../lib/hoja/elementos.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Elemento } from '../piezas/Elemento.tsx'
type Props = { hoja: Hoja; abre?: () => void }
/** Los elementos que maneja, el principal más grande. Quien puede editar los pulsa */
export function Elementos({ hoja, abre }: Props) {
  const suyos = elementosDe(hoja)
  if (!suyos.length && !abre) return null
  const piezas = suyos.map((clave, i) => (
    <span key={clave}>
      <Elemento clave={clave} lado={i ? 56 : 72} />
      {nombreDeElemento(clave)}
      {!i && suyos.length > 1 && <span className="solo-lector">, principal</span>}
    </span>
  ))
  if (!abre) return <div className="sus-elementos">{piezas}</div>
  return (
    <button type="button" className="sus-elementos" onClick={abre}>
      {piezas}
      <span>
        <span className="hueco-de-elemento" aria-hidden="true">
          <svg width="16" height="16" stroke="currentColor" strokeWidth="2">
            <path d="M8 1v14M1 8h14" />
          </svg>
        </span>
        {suyos.length ? 'Cambiar' : 'Añadir elemento'}
      </span>
    </button>
  )
}
