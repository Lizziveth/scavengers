import type { FichaDeOrigen, OrigenEntero } from './tipos.ts'
const plural = (n: number, una: string, varias: string) =>
  `${n} ${n === 1 ? una : varias}`
/** 6 subrazas, 1 evolución o una raya si no se sabe */
export function cuantasTiene({ subrazas, evoluciones }: FichaDeOrigen) {
  if (subrazas?.length) return plural(subrazas.length, 'subraza', 'subrazas')
  if (evoluciones) return plural(evoluciones, 'evolución', 'evoluciones')
  return '—'
}
const DATOS = [
  ['Alineación', '[alineación]'],
  ['Movimiento base', '[movimiento]'],
  ['Ventajas', '[ventajas]'],
  ['Visión', '[visión]'],
  ['Evoluciones', '[n.º]'],
] as const
/** La ficha de una raza. Lo que no se sabe va entre corchetes */
export function fichaDe({ ficha }: Pick<OrigenEntero, 'ficha'>): [string, string][] {
  const falta = new Map<string, string>(DATOS)
  const suyos = ficha.datos ?? DATOS.map(([nombre]): [string, string] => [nombre, ''])
  return suyos.map(([nombre, valor]) => [
    nombre,
    valor || (falta.get(nombre) ?? `[${nombre.toLowerCase()}]`),
  ])
}
