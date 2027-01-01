import { ELEMENTOS } from '../elementos.ts'
import type { Entrada, OrigenEntero } from './tipos.ts'
/** Adónde lleva. Un + en una dirección significa espacio: hay que escribirlo %2B */
export const rutaDe = ({ ruta }: Pick<Entrada, 'ruta'>) =>
  encodeURI(ruta).replace(/[+&]/g, encodeURIComponent)
/** La página de una clase o una raza. Los otros poderes no tienen: su lista */
export function rutaDeOrigen({ tipo, slug }: Pick<OrigenEntero, 'tipo' | 'slug'>) {
  if (tipo === 'poder') return `/mecanicas/habilidades?de=${slug}`
  return `/mecanicas/${tipo === 'clase' ? 'clases' : 'razas'}/${slug}`
}
/** El sitio de un elemento o de una fusión en Mecánicas */
export const enLaWiki = (clave: string) =>
  `/mecanicas/elementos${ELEMENTOS.includes(clave) ? '?ver=' : '#'}${clave}`
