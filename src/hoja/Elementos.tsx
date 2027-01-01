import { Link } from 'react-router'
import { ELEMENTOS, nombreDeElemento } from '../lib/elementos.ts'
import { elementosDe } from '../lib/hoja/elementos.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Elemento } from '../piezas/Elemento.tsx'
type Props = { hoja: Hoja; abre?: () => void }
/** Su sitio en Mecánicas */
const enLaWiki = (clave: string) =>
  `/mecanicas/elementos${ELEMENTOS.includes(clave) ? '?ver=' : '#'}${clave}`
/** Los elementos que maneja, el principal más grande. A quien puede editar le abren
 * la ventana para cambiarlos; a los demás los llevan a la wiki */
export function Elementos({ hoja, abre }: Props) {
  const suyos = elementosDe(hoja)
  if (!suyos.length && !abre) return null
  const piezas = suyos.map((clave, i) => {
    const pieza = (
      <>
        <Elemento clave={clave} lado={i ? 56 : 72} />
        {nombreDeElemento(clave)}
        {!i && suyos.length > 1 && <span className="solo-lector">, principal</span>}
      </>
    )
    if (abre) return <span key={clave}>{pieza}</span>
    return (
      <Link key={clave} to={enLaWiki(clave)}>
        {pieza}
      </Link>
    )
  })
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
