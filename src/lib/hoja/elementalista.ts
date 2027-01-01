import {
  CON_DIBUJO,
  ELEMENTOS,
  esFusion,
  NATURALES,
  nombreDeElemento,
  OTROS,
} from '../elementos.ts'
import { sinTildes } from '../formulas/piezas.ts'
import { elementosDe, fusionesCon } from './elementos.ts'
import { camino } from './familias.ts'
import type { Habilidad } from './habilidades.ts'
import type { Hoja, Origen } from './tipos.ts'
const SU_SLUG = 'elementalista'
const esSuCamino = (pasos: Origen[]) => pasos.some((o) => o.slug === SU_SLUG)
/** "electricidad" y "rayo" son la misma */
const CLAVES = new Map(
  [...CON_DIBUJO].flatMap((e) => [
    [e, e],
    [sinTildes(nombreDeElemento(e)), e],
  ]),
)
/** De qué elementos es: lo que dice su campo Elemento o, si no, sus etiquetas */
export function elementosDeHabilidad(
  h: Pick<Habilidad, 'elemento' | 'etiquetas'>,
): string[] {
  const escritos = sinTildes(h.elemento ?? '')
    .split(/,|\/|\+| y /)
    .flatMap((x) => CLAVES.get(x.trim()) ?? [])
  return escritos.length ? escritos : h.etiquetas.filter((e) => CON_DIBUJO.has(e))
}
/** Una que no es de ningún elemento es de todos. Sin elementos en la hoja, todas */
export const leToca = (
  h: Pick<Habilidad, 'elemento' | 'etiquetas'>,
  suyos: string[],
) => {
  const de = elementosDeHabilidad(h)
  return !suyos.length || !de.length || de.some((e) => suyos.includes(e))
}
/** De las de elementalista, las de sus elementos. Las demás, tal cual.
 * Las que alguien colocó a mano en un grupo de la hoja se quedan siempre */
export function deSusElementos(
  hoja: Pick<Hoja, 'ajustes' | 'identidad'>,
  todos: Origen[],
  lista: Habilidad[],
): Habilidad[] {
  const suyos = elementosDe(hoja)
  const delCamino = new Set(
    todos.filter((o) => esSuCamino(camino(o, todos))).map((o) => o.id),
  )
  return lista.flatMap((h) => {
    const depende = delCamino.has(h.origen_id ?? 0) && !h.propia && !h.grupo
    if (!depende) return h
    if (!leToca(h, suyos)) return []
    const de = elementosDeHabilidad(h)
    const suyo = de.find((e) => suyos.includes(e)) ?? de[0]
    return suyo ? { ...h, delElemento: nombreDeElemento(suyo) } : h
  })
}
/** Si ese camino, de la primera clase a la última, es el del elementalista */
export const esElementalista = esSuCamino
/** Qué se puede elegir en la hoja. Un elementalista, solo los ocho de base; las
 * fusiones, cuando ya ha evolucionado. El GM, todo. Lo que ya tiene sale siempre */
export function elegibles(
  hoja: Pick<Hoja, 'origenes'>,
  todos: Origen[],
  suyos: string[],
  esGM: boolean,
) {
  const caminos = hoja.origenes.map((o) => camino(o.origen, todos)).filter(esSuCamino)
  const limitado = caminos.length > 0
  const evolucionado = caminos.some((c) => c.at(-1)?.slug !== SU_SLUG)
  const suya = (e: string) => suyos.includes(e)
  return {
    limitado,
    naturales: NATURALES,
    otros: limitado && !esGM ? OTROS.filter(suya) : OTROS,
    fusiones:
      limitado && !evolucionado && !esGM ? suyos.filter(esFusion) : fusionesCon(suyos),
  }
}
export const NOMBRES_DE_ELEMENTOS = [
  ...ELEMENTOS,
  ...[...CON_DIBUJO].filter(esFusion),
].map(nombreDeElemento)
