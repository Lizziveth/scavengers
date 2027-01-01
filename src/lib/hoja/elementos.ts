import { ELEMENTOS, FUSIONES, nombreDeElemento } from '../elementos.ts'
import type { Ajustes, Hoja } from './tipos.ts'
/** Las hojas de antes los llevan escritos en Identidad: "Fuego, Luz" */
const escritos = ({ identidad }: Pick<Hoja, 'identidad'>) => {
  const texto = (identidad.elementos ?? '').toLowerCase()
  return ELEMENTOS.filter((e) => texto.includes(nombreDeElemento(e).toLowerCase()))
}
type ConElementos = Pick<Hoja, 'ajustes' | 'identidad' | 'sinUso'>
/** Los suyos, con el principal delante. Sin los que el GM ha quitado a los
 * elementalistas, que siguen guardados */
export function elementosDe(hoja: ConElementos): string[] {
  const { afines = escritos(hoja), elementoAlto } = hoja.ajustes
  return afines
    .filter((e) => !hoja.sinUso?.includes(e))
    .toSorted((a, b) => Number(b === elementoAlto) - Number(a === elementoAlto))
}
/** Las fusiones a su alcance: las de dos elementos que tiene, y las que ya lleva */
export const fusionesCon = (suyos: string[]) =>
  FUSIONES.filter(
    (f) => suyos.includes(f.clave) || f.de.every((e) => suyos.includes(e)),
  ).map((f) => f.clave)
/** Cómo se guardan. El primero es el principal */
export const comoAjustes = (
  elementos: string[],
): Pick<Ajustes, 'afines' | 'elementoAlto'> => ({
  afines: elementos,
  elementoAlto: elementos[0] ?? '',
})
