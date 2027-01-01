import { esDado, probar } from '../formulas/probar.ts'
import { NOMBRES, SIGLAS } from '../hoja/tipos.ts'
import { conSigno, leerNumero, numero } from '../numeros.ts'
import { crece, tieneDados } from './combate.ts'
import { elegidasDe } from './etiquetas.ts'
import type { Ambito, ClaseDeAmbito, Efecto, Modificador, Paso, Que } from './tipos.ts'
export type Elegida = readonly [clase: ClaseDeAmbito, valor: string]
/** Lo que se ve en la ventana */
export type Formulario = {
  que: Que
  /** +15, −25 o (INT + STR) / 2 */
  cuanto: string
  unidad: '%' | 'puntos'
  /** De qué lista se está eligiendo */
  donde: 'todas' | ClaseDeAmbito
  /** Las elegidas, de cualquier lista. Vacío: en todas */
  elegidas: Elegida[]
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
  elegidas: [],
  paso: 'terceros',
  de: 'general',
  cuando: '',
}
/** Lo que se elige en "Qué cambia". Algunos piden elegir otra cosa al lado */
type Grupo = { texto: string; al_lado?: string; cuales: [Que, string][] }
const suelto = (que: Que, texto: string): Grupo => ({ texto, cuales: [[que, texto]] })
export const QUE_CAMBIA: Grupo[] = [
  suelto('dano', 'Daño que hago'),
  suelto('reduccion', 'Daño que recibo'),
  {
    texto: 'Estadística',
    al_lado: 'Cuál',
    cuales: [
      ...SIGLAS.map((s) => [s, `${s}, ${NOMBRES[s].toLowerCase()}`] as [Que, string]),
      ['TODAS', 'Todas menos ATK y MATK'],
      ['ASPD', 'ASPD'],
      ['DEF', 'DEF'],
      ['MDEF', 'MDEF'],
      ['HPMAX', 'Vida máxima'],
      ['SPMAX', 'SP máximo'],
    ],
  },
  suelto('dano_critico', 'Daño crítico'),
  {
    texto: 'Recuperar cada ronda',
    al_lado: 'Qué',
    cuales: [
      ['vida_ronda', 'Vida'],
      ['sp_ronda', 'SP'],
    ],
  },
  suelto('escudo', 'Escudo'),
  suelto('aparte', 'Daño aparte, fuera de la cuenta'),
]
/** Ya no se ofrecen. Solo salen en lo que ya los tenía */
const DE_ANTES: Grupo[] = [
  suelto('base', 'La base de la fórmula'),
  suelto('umbral', 'Golpes que no me afectan, hasta'),
  suelto('sin_defensa', 'Mis defensas bajan a 0'),
  suelto('MOV', 'Movimiento'),
  suelto('critico', 'Probabilidad de crítico'),
  suelto('tirada', 'Mis tiradas'),
  suelto('retirada', 'Retirada de dado'),
]
export function gruposPara(que: Que) {
  const suyo = (g: Grupo) => g.cuales.some(([q]) => q === que)
  const grupos = [...QUE_CAMBIA, ...DE_ANTES.filter(suyo)]
  return { grupos, grupo: grupos.find(suyo) ?? grupos[0] }
}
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
/** Cambia el formulario y corrige la unidad si ya no vale */
export function cambiado(f: Formulario, cambios: Partial<Formulario>): Formulario {
  const nuevo = { ...f, ...cambios }
  const posibles = unidades(nuevo.que)
  if (!posibles.includes(nuevo.unidad)) nuevo.unidad = posibles[0]
  // 1D6 son puntos, no un tanto por ciento
  if (tieneDados(nuevo.cuanto) && posibles.includes('puntos')) nuevo.unidad = 'puntos'
  return nuevo
}
/** Los que se pueden limitar a unas habilidades */
export const conAmbito = (que: Que) =>
  ['dano', 'suma', 'base', 'aparte', 'dano_critico'].includes(que)
/** +15 → 15. Si no es un número, tiene que ser una fórmula */
function leerCuanto(texto: string, que: Que) {
  const limpio = texto.trim().replace(/^\+/, '')
  const n = leerNumero(limpio)
  if (n !== null) return limpio ? n : null
  const prueba = probar(limpio)
  // Un dado solo puede sumar daño: una estadística no se tira
  const dados = ['dano', 'aparte'].includes(que)
  return prueba.bien && prueba.pide.every((d) => dados && esDado(d)) ? limpio : null
}
/** Ha dicho que no es en todas, pero no ha elegido ninguna */
export const faltaElegir = (f: Formulario) =>
  conAmbito(f.que) && f.donde !== 'todas' && !f.elegidas.length
/** El efecto, o null si falta algo */
export function aEfecto(f: Formulario, nombre: string): Efecto | null {
  const n = f.que === 'sin_defensa' ? 1 : leerCuanto(f.cuanto, f.que)
  if (n === null || faltaElegir(f)) return null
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
    const ambito: Record<string, string[]> = {}
    for (const [clase, valor] of f.elegidas) (ambito[clase] ??= []).push(valor)
    e.ambito = ambito as Ambito
  }
  if (f.cuando) {
    e.cuando = f.cuando
    if (/^(im)?par$/.test(f.cuando)) e.nombre = nombre
  }
  return e
}
export function aFormulario(e: Efecto): Formulario {
  const elegidas = elegidasDe(e.ambito)
  const { cantidad: n } = e
  const darVuelta = (x: number | string) => (typeof x === 'number' ? -x : alReves(x))
  const visto = e.que === 'reduccion' ? darVuelta(n) : n
  return {
    que: e.que === 'suma' ? 'dano' : e.que,
    cuanto: typeof visto === 'number' ? signo(visto) : visto,
    unidad: e.unidad ?? 'puntos',
    donde: elegidas[0]?.[0] ?? 'todas',
    elegidas,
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
  return porCargas || efectos.some(crece) ? 'contador' : 'interruptor'
}
