/** Lo que vale cada cosa */
export type Valores = Record<string, number>
export type Nodo =
  | { t: 'num'; v: number }
  | { t: 'var'; n: string }
  | { t: 'dado'; clave: string }
  | { t: 'op'; o: '+' | '-' | '*' | '/'; a: Nodo; b: Nodo }
  | { t: 'menos'; a: Nodo }
  | { t: 'fn'; n: string; args: Nodo[] }
/** Lo que sale de la hoja. MAYOR y SEGUNDA son las dos estadísticas más altas */
const STATS = 'STR AGI DEX CNS INT LCK CHR SAB ATK MATK MAYOR SEGUNDA'
const RESTO = 'HP HPMAX SP SPMAX NIVEL ASPD MOV DEF MDEF'
export const DE_LA_HOJA = `${STATS} ${RESTO}`.split(' ')
/** Algunas clases llaman de otra forma al SP */
const OTROS_NOMBRES: Record<string, string> = { NE: 'SP', EN: 'SP', NEMAX: 'SPMAX' }
export const FUNCIONES: Record<string, (...x: number[]) => number> = {
  min: Math.min,
  max: Math.max,
  suelo: Math.floor,
  techo: Math.ceil,
}
export const sinTildes = (s: string) =>
  s
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
export function nombreDeDato(palabra: string) {
  const grande = palabra.toUpperCase()
  const n = OTROS_NOMBRES[grande] ?? grande
  return DE_LA_HOJA.includes(n) ? n : sinTildes(palabra)
}
