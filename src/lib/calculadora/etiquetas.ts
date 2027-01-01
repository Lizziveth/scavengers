import type { Habilidad } from '../hoja/habilidades.ts'
import type { Hoja } from '../hoja/tipos.ts'
import type { Ambito, ClaseDeAmbito } from './tipos.ts'
const ELEMENTOS =
  'fuego,agua,viento,tierra,rayo,planta,luz,oscuridad,tiempo,gravedad'.split(',')
/** Las suyas, más las que dependen de quién la usa */
export function etiquetasDe(
  h: Pick<Habilidad, 'etiquetas'>,
  { ajustes, sinUso }: Pick<Hoja, 'ajustes' | 'sinUso'>,
): string[] {
  const elemento = h.etiquetas.find((e) => ELEMENTOS.includes(e))
  if (!elemento) return h.etiquetas
  // Sin elementos apuntados, no se sabe: cuentan todos
  const suyo = !ajustes.afines?.length || ajustes.afines.includes(elemento)
  const afin = suyo && !sinUso?.includes(elemento)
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
  /** Cómo se llama la clase de la que es: Hunter. Cuenta como un grupo más */
  clases?: string[]
  /** El slug de su clase, raza o poder */
  origen: string
}
/** [['etiquetas', 'fuego'], ['grupo', 'Maga roja']] */
export const elegidasDe = (ambito: Ambito = {}) =>
  Object.entries(ambito).flatMap(([clase, v]) =>
    [v].flat().map((valor) => [clase as ClaseDeAmbito, valor] as const),
  )
export function afecta(ambito: Ambito | undefined, x: EnSuSitio) {
  const suyas = {
    etiquetas: x.etiquetas,
    grupo: [x.grupo, ...(x.clases ?? [])],
    origen: [x.origen],
    habilidad: [x.habilidad.nombre],
  }
  const elegidas = elegidasDe(ambito)
  return (
    !elegidas.length || elegidas.some(([clase, valor]) => suyas[clase].includes(valor))
  )
}
