import { probar } from '../formulas/probar.ts'
import { NOMBRES, SIGLAS } from '../hoja/tipos.ts'
import { conSigno, leerNumero, numero } from '../numeros.ts'
import type { Ambito, Efecto, Modificador, Paso, Que } from './tipos.ts'
/** Lo que se ve en la ventana */
export type Formulario = {
  que: Que
  /** +15, −25 o (INT + STR) / 2 */
  cuanto: string
  unidad: '%' | 'puntos'
  donde: 'todas' | keyof Ambito
  cual: string
  paso: Paso
  /** De qué protege */
  de: string
  cuando: string
}
export const EN_BLANCO: Formulario = {
  que: 'dano',
  cuanto: '',
  unidad: '%',
  donde: 'todas',
  cual: '',
  paso: 'terceros',
  de: 'general',
  cuando: '',
}
export const QUE_CAMBIA: [Que, string][] = [
  ['dano', 'Daño que hago'],
  ['reduccion', 'Daño que recibo'],
  ...SIGLAS.map((s) => [s, `${s}, ${NOMBRES[s].toLowerCase()}`] as [Que, string]),
  ['ASPD', 'ASPD'],
  ['MOV', 'Movimiento'],
  ['vida_ronda', 'Vida que recupero cada ronda'],
  ['sp_ronda', 'SP que recupero cada ronda'],
  ['HPMAX', 'Vida máxima'],
  ['SPMAX', 'SP máximo'],
  ['DEF', 'DEF'],
  ['MDEF', 'MDEF'],
  ['critico', 'Probabilidad de crítico'],
  ['dano_critico', 'Daño crítico'],
  ['tirada', 'Mis tiradas'],
  ['retirada', 'Retirada de dado'],
  ['base', 'La base de la fórmula'],
  ['aparte', 'Daño aparte, fuera de la cuenta'],
  ['escudo', 'Escudo'],
  ['umbral', 'Golpes que no me afectan, hasta'],
  ['sin_defensa', 'Mis defensas bajan a 0'],
]
/** Los que solo tienen sentido en % o solo en puntos */
const SOLO_PORCIENTO = ['reduccion']
const SOLO_PUNTOS =
  'base,aparte,critico,dano_critico,tirada,retirada,escudo,umbral,sin_defensa'.split(
    ',',
  )
/** Los que protegen de una clase de daño */
export const conDano = (que: Que) => ['reduccion', 'umbral'].includes(que)
/** 10 + NIVEL ↔ −(10 + NIVEL). Con probar se sabe si el paréntesis es el de fuera */
function alReves(formula: string) {
  const dentro = /^−\((.*)\)$/.exec(formula)?.[1]
  return dentro && probar(dentro).bien ? dentro : `−(${formula})`
}

export function unidades(que: Que): Formulario['unidad'][] {
  if (SOLO_PORCIENTO.includes(que)) return ['%']
  return SOLO_PUNTOS.includes(que) ? ['puntos'] : ['%', 'puntos']
}
/** Los que se pueden limitar a unas habilidades */
export const conAmbito = (que: Que) =>
  ['dano', 'suma', 'base', 'aparte', 'dano_critico'].includes(que)
/** +15 → 15. Si no es un número, tiene que ser una fórmula */
function leerCuanto(texto: string) {
  const limpio = texto.trim().replace(/^\+/, '')
  const n = leerNumero(limpio)
  if (n !== null) return limpio ? n : null
  const prueba = probar(limpio)
  return prueba.bien && !prueba.pide.length ? limpio : null
}
/** El efecto, o null si falta algo */
export function aEfecto(f: Formulario, nombre: string): Efecto | null {
  const n = f.que === 'sin_defensa' ? 1 : leerCuanto(f.cuanto)
  if (n === null || (f.donde !== 'todas' && conAmbito(f.que) && !f.cual)) return null
  const plano = f.que === 'dano' && f.unidad === 'puntos'
  const e: Efecto = { que: plano ? 'suma' : f.que, cantidad: n }
  if (f.unidad === '%') e.unidad = '%'
  if (f.que === 'dano' && !plano) e.paso = f.paso
  if (f.que === 'reduccion') {
    // En la ventana, −40 es recibir menos. En la base se guarda lo que reduce
    e.cantidad = typeof n === 'number' ? -n : alReves(n)
  }
  if (conDano(f.que)) e.de = f.de

  if (f.que === 'aparte') e.nombre = 'de daño aparte'
  if (conAmbito(f.que) && f.donde !== 'todas') {
    e.ambito = { [f.donde]: f.donde === 'etiquetas' ? f.cual.split(',') : f.cual }
  }
  if (f.cuando) {
    e.cuando = f.cuando
    if (/^(im)?par$/.test(f.cuando)) e.nombre = nombre
  }
  return e
}
export function aFormulario(e: Efecto): Formulario {
  const [donde, valor] = Object.entries(e.ambito ?? { todas: '' })[0]
  const { cantidad: n } = e
  const darVuelta = (x: number | string) => (typeof x === 'number' ? -x : alReves(x))
  const visto = e.que === 'reduccion' ? darVuelta(n) : n
  return {
    que: e.que === 'suma' ? 'dano' : e.que,
    cuanto: typeof visto === 'number' ? signo(visto) : visto,
    unidad: e.unidad ?? 'puntos',
    donde: donde as Formulario['donde'],
    cual: String(valor),
    paso: e.paso ?? 'terceros',
    de: e.de ?? 'general',
    cuando: e.cuando ?? '',
  }
}
/** Con decimales si los hay: +2,5 */
const signo = (n: number) =>
  Number.isInteger(n) ? conSigno(n) : `${n > 0 ? '+' : ''}${numero(n, 2)}`
/** Cómo se enciende, según lo elegido en Cuándo */
export function controlDe(efectos: Efecto[], porCargas: boolean, antes?: Modificador) {
  if (antes?.control === 'opciones') return 'opciones'
  if (efectos.some((e) => /^(im)?par$/.test(e.cuando ?? ''))) return 'automatica'
  return porCargas ? 'contador' : 'interruptor'
}
