import type { Origen } from '../../lib/hoja/tipos.ts'
import { listaDeBonos } from '../../lib/mecanicas/bonos.ts'
import { conSigno } from '../../lib/numeros.ts'
import { Columna } from '../../piezas/Caja.tsx'
/** Lo que la wiki todavía no dice de una clase */
function loQueFalta({ nivel, porNivel, bonos }: Origen) {
  const falta: string[] = []
  if (porNivel?.HP === undefined) falta.push('Vida por nivel')
  if (porNivel?.SP === undefined) falta.push('SP por nivel')
  if (nivel && !bonos) falta.push('bonos')
  return falta
}
/** Avisa de las clases a las que les faltan números en Mecánicas */
export function FaltaEnMecanicas({ pasos }: { pasos: Origen[] }) {
  const faltan = pasos.filter((o) => loQueFalta(o).length)
  if (!faltan.length) return null
  return (
    <div role="status">
      {faltan.map((o) => (
        <p key={o.id} className="error">
          A {o.nombre} le faltan en Mecánicas: {loQueFalta(o).join(', ')}.
        </p>
      ))}
      <p className="t-dato suave">
        {faltan.some((o) => o.nivel && loQueFalta(o).length > (o.bonos ? 0 : 1)) &&
          'Mientras tanto, sus niveles cuentan como los de la clase anterior. '}
        Corrígelo a mano: la Vida y el SP en Ajustes de la hoja, y las estadísticas en
        la columna Bonos. O, cuando estén en Mecánicas, pulsa la clase y «Poner al día
        con Mecánicas».
      </p>
    </div>
  )
}
/** Lo que suma cada clase al conseguirla */
export function BonosDeClase({ pasos }: { pasos: Origen[] }) {
  const con = pasos.filter((o) => o.nivel && o.bonos)
  if (!con.length) return null
  return (
    <Columna g={8}>
      {con.map((o) => (
        <p key={o.id} className="t-dato suave">
          {o.nombre} suma{' '}
          {listaDeBonos(o.bonos ?? {})
            .map(([s, n]) => `${typeof n === 'number' ? conSigno(n) : n} ${s}`)
            .join(', ')}
        </p>
      ))}
    </Columna>
  )
}
