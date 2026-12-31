import { sinTildes } from '../formulas/piezas.ts'
import type { Sesion } from './tipos.ts'
const ENLACE = /\[\[([^\]|]+)(?:\|[^\]]+)?\]\]/g
/** ¿Se nombra en la sesión? Cuenta si jugó, si hay un enlace o si fue allí */
export function apareceEn(
  nombre: string,
  sesion: Pick<Sesion, 'contenido' | 'lugar' | 'participan' | 'cambios'>,
  suHoja?: number,
) {
  if (suHoja && sesion.participan.includes(suHoja)) return true
  const este = sinTildes(nombre)
  const enlaces = [...sesion.contenido.matchAll(ENLACE)].map((m) => m[1])
  const nombrados = [...enlaces, sesion.lugar ?? '', ...sesion.cambios.map(([n]) => n)]
  // Un nombre puede ir entre corchetes si todavía no es seguro
  return nombrados.some((n) => sinTildes(n.replace(/[[\]]/g, '').trim()) === este)
}
/** '98% 77% 2.28' → cómo se coloca la imagen dentro de su hueco */
export function deEncuadre(encuadre: string | null) {
  const [x = '50%', y = '30%', aumento = '1'] = encuadre?.split(' ') ?? []
  return {
    objectPosition: `${x} ${y}`,
    transformOrigin: `${x} ${y}`,
    scale: aumento,
  }
}
