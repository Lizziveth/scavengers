import {
  CON_DIBUJO,
  ELEMENTOS,
  esFusion,
  NATURALES,
  nombreDeElemento,
  OTROS,
} from '../elementos.ts'
import { usoDe, type Usos } from '../mecanicas/usos.ts'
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
/** De qué elementos es: lo que dice su campo Elemento o, si está vacío, sus etiquetas.
 * "Básicas" no es ningún elemento: es de todos, aunque sea de fuego */
export function elementosDeHabilidad(
  h: Pick<Habilidad, 'elemento' | 'etiquetas'>,
): string[] {
  if (!h.elemento?.trim()) return h.etiquetas.filter((e) => CON_DIBUJO.has(e))
  return sinTildes(h.elemento)
    .split(/,|\/|\+| y /)
    .flatMap((x) => CLAVES.get(x.trim()) ?? [])
}
/** Una que no es de ningún elemento es de todos */
export const leToca = (
  h: Pick<Habilidad, 'elemento' | 'etiquetas'>,
  suyos: string[],
) => {
  const de = elementosDeHabilidad(h)
  return !de.length || de.some((e) => suyos.includes(e))
}
/** De las de elementalista, las de sus elementos. Las demás, tal cual.
 * Las que alguien colocó a mano en un grupo de la hoja se quedan siempre */
export function deSusElementos(
  hoja: Pick<Hoja, 'ajustes' | 'identidad' | 'sinUso'>,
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
/** La hoja sin los elementos que un elementalista no puede usar, y sin los fits de los
 * que no tiene. Todo sigue guardado, y vuelve al ganar el elemento */
export function conLoSuyo(guardada: Hoja, todos: Origen[], usos: Usos): Hoja {
  const esDeElla = guardada.origenes.some((o) => esSuCamino(camino(o.origen, todos)))
  const hoja: Hoja = { ...guardada, sinUso: [] }
  if (esDeElla) {
    hoja.sinUso = elementosDe(hoja).filter((e) => usoDe(usos, e) === 'no')
  }
  const suyos = elementosDe(hoja)
  const guardados = hoja.fitsGuardados ?? hoja.fits
  const fits = guardados.filter(({ fit }) =>
    leToca({ elemento: fit.elemento ?? null, etiquetas: [] }, suyos),
  )
  return { ...hoja, fits, fitsGuardados: guardados }
}
/** Si ese camino, de la primera clase a la última, es el del elementalista */
export const esElementalista = esSuCamino
/** Qué se puede elegir en la hoja. Un elementalista, los que el GM le deja; las
 * fusiones, cuando ya ha evolucionado o si las pone el GM */
export function elegibles(
  hoja: Pick<Hoja, 'origenes'>,
  todos: Origen[],
  suyos: string[],
  esGM: boolean,
  usos: Usos,
) {
  const caminos = hoja.origenes.map((o) => camino(o.origen, todos)).filter(esSuCamino)
  const limitado = caminos.length > 0
  const conFusiones = !limitado || caminos.some((c) => c.at(-1)?.slug !== SU_SLUG)
  const puede = (e: string) => !limitado || usoDe(usos, e) !== 'no'
  return {
    naturales: NATURALES.filter(puede),
    otros: OTROS.filter(puede),
    fusiones: (conFusiones || esGM
      ? fusionesCon(suyos)
      : suyos.filter(esFusion)
    ).filter(puede),
    /** Las ve solo por ser GM */
    soloGM: !conFusiones && esGM,
  }
}
export const NOMBRES_DE_ELEMENTOS = [
  ...ELEMENTOS,
  ...[...CON_DIBUJO].filter(esFusion),
].map(nombreDeElemento)
