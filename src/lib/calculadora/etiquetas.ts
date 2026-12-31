import type { Habilidad } from '../hoja/habilidades.ts'
import type { Hoja } from '../hoja/tipos.ts'
import type { Ambito } from './tipos.ts'
const ELEMENTOS =
  'fuego,agua,viento,tierra,rayo,planta,luz,oscuridad,tiempo,gravedad'.split(',')
/** Las suyas, más las que dependen de quién la usa */
export function etiquetasDe(
  h: Pick<Habilidad, 'etiquetas'>,
  { ajustes }: Pick<Hoja, 'ajustes'>,
): string[] {
  const elemento = h.etiquetas.find((e) => ELEMENTOS.includes(e))
  if (!elemento) return h.etiquetas
  const afin = ajustes.afines?.includes(elemento) ?? true
  const mas = [afin ? 'afin' : 'no_afin']
  if (h.etiquetas.includes('natura') && elemento !== ajustes.elementoAlto) {
    mas.push('otro_elemento')
  }
  return [...h.etiquetas, ...mas]
}
/** Una habilidad con su sitio en la hoja */
export type EnSuSitio = {
  habilidad: Habilidad
  etiquetas: string[]
  grupo: string
  /** El slug de su clase, raza o poder */
  origen: string
}
export function afecta(ambito: Ambito | undefined, x: EnSuSitio) {
  if (!ambito) return true
  if (ambito.habilidad) return ambito.habilidad === x.habilidad.nombre
  if (ambito.grupo) return ambito.grupo === x.grupo
  if (ambito.origen) return ambito.origen === x.origen
  return !ambito.etiquetas || ambito.etiquetas.some((e) => x.etiquetas.includes(e))
}
