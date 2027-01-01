import { ELEMENTOS } from '../calculadora/defensa.ts'
import type { Ajustes, Hoja } from './tipos.ts'
/** Los ocho que se pueden escoger al crear un personaje */
export const NATURALES = [
  'fuego',
  'tierra',
  'agua',
  'viento',
  'rayo',
  'luz',
  'oscuridad',
  'planta',
]
/** Estos se consiguen jugando */
export const RAROS = ['tiempo', 'gravedad']
const TODOS = [...NATURALES, ...RAROS]
export const nombreDeElemento = (clave: string) => ELEMENTOS[clave] ?? clave
/** Las hojas de antes los llevan escritos en Identidad: "Fuego, Luz" */
const escritos = ({ identidad }: Pick<Hoja, 'identidad'>) => {
  const texto = (identidad.elementos ?? '').toLowerCase()
  return TODOS.filter((e) => texto.includes(nombreDeElemento(e).toLowerCase()))
}
/** Los suyos, con el principal delante */
export function elementosDe(hoja: Pick<Hoja, 'ajustes' | 'identidad'>): string[] {
  const { afines = escritos(hoja), elementoAlto } = hoja.ajustes
  return afines.toSorted(
    (a, b) => Number(b === elementoAlto) - Number(a === elementoAlto),
  )
}
/** Cómo se guardan. El primero es el principal */
export const comoAjustes = (
  elementos: string[],
): Pick<Ajustes, 'afines' | 'elementoAlto'> => ({
  afines: elementos,
  elementoAlto: elementos[0] ?? '',
})
