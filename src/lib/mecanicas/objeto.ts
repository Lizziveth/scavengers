import { conSigno } from '../numeros.ts'
import { listaDeBonos } from './bonos.ts'
import type { ObjetoDeWiki } from './tipos.ts'
/** Vespera, el Telar de la Voz Olvidada */
export function nombreEntero({ nombre, subtitulo }: ObjetoDeWiki) {
  if (!subtitulo) return nombre
  return `${nombre}, ${subtitulo.charAt(0).toLowerCase()}${subtitulo.slice(1)}`
}
/** [['STR', '+20'], ['MOV', '−20 %']] */
export const bonosDe = ({ bonos }: Pick<ObjetoDeWiki, 'bonos'>) =>
  listaDeBonos(bonos).map(([sigla, n]): [string, string] => [
    sigla,
    typeof n === 'number' ? conSigno(n) : /^\d/.test(n) ? `+${n}` : n,
  ])
/** El archivo de la silueta. De los accesorios hay cuatro: el primero */
export const siluetaDe = (puesto: string | null) =>
  !puesto || puesto === 'Accesorio' ? 'Accesorio 1' : puesto
