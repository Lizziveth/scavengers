import type { Cambios } from './guardar.ts'
import type { Ajustes, Hoja } from './tipos.ts'
/** Lo cambiado y todavía sin guardar. De los ajustes, solo los tocados */
export type Borrador = Omit<Cambios, 'ajustes'> & { ajustes?: Partial<Ajustes> }
/** Un borrador más otro cambio */
export function junta(antes: Borrador, cambios: Borrador): Borrador {
  return { ...antes, ...cambios, ajustes: { ...antes.ajustes, ...cambios.ajustes } }
}
/** Cómo quedaría la hoja si se guardara ahora */
export function conBorrador(hoja: Hoja, borrador: Borrador): Hoja {
  return { ...hoja, ...borrador, ajustes: { ...hoja.ajustes, ...borrador.ajustes } }
}
