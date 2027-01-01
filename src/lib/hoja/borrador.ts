import type { Cambios } from './guardar.ts'
import type { Ajustes, Hoja } from './tipos.ts'
type Trozos = Record<string, unknown>
/** Lo cambiado y todavía sin guardar. De los ajustes, las estadísticas y la Vida,
 * solo lo tocado: así no pisa lo que llega mientras, como los bonos de una clase */
export type Borrador = Omit<Cambios, 'ajustes'> & { ajustes?: Partial<Ajustes> }
const CEROS: Record<string, Trozos> = {
  stats: { base: 0, nivel: 0, evo: 0, bonos: 0 },
  vida: { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 },
}
const esObjeto = (x: unknown): x is Trozos => typeof x === 'object' && x !== null
/** De cada apartado, lo que es distinto de como está guardado */
function tocado<T extends object>(antes: T, ahora: T): T {
  const viejo = antes as Trozos
  const trozos = Object.entries(ahora).flatMap(([clave, valor]) => {
    if (!esObjeto(valor)) return valor === viejo[clave] ? [] : [[clave, valor]]
    const era = esObjeto(viejo[clave]) ? viejo[clave] : {}
    const nuevo = Object.entries(valor).filter(([k, v]) => v !== (era[k] ?? 0))
    return nuevo.length ? [[clave, Object.fromEntries(nuevo)]] : []
  })
  return Object.fromEntries(trozos)
}
function pon<T extends object>(antes: T, trozos: T | undefined, ceros?: Trozos): T {
  const todo = { ...antes } as Trozos
  for (const [clave, valor] of Object.entries(trozos ?? {})) {
    const cero = ceros ?? (['vida', 'sp'].includes(clave) ? CEROS.vida : {})
    todo[clave] = esObjeto(valor)
      ? { ...cero, ...(todo[clave] as Trozos), ...valor }
      : valor
  }
  return todo as T
}
/** Un borrador más otro cambio */
export function junta(hoja: Hoja, antes: Borrador, cambios: Borrador): Borrador {
  const { stats, recursos } = cambios
  return {
    ...antes,
    ...cambios,
    ...(stats && { stats: tocado(hoja.stats, stats) }),
    ...(recursos && { recursos: tocado(hoja.recursos, recursos) }),
    ajustes: { ...antes.ajustes, ...cambios.ajustes },
  }
}
/** Cómo quedaría la hoja si se guardara ahora */
export function conBorrador(hoja: Hoja, borrador: Borrador): Hoja {
  return {
    ...hoja,
    ...borrador,
    stats: pon(hoja.stats, borrador.stats, CEROS.stats),
    recursos: pon(hoja.recursos, borrador.recursos),
    ajustes: { ...hoja.ajustes, ...borrador.ajustes },
  }
}
