import { calcular } from '../formulas/calcular.ts'
import { leer } from '../formulas/leer.ts'
import type { Nodo, Valores } from '../formulas/piezas.ts'
import { susConjuntos } from '../hoja/conjuntos.ts'
import { valoresDe } from '../hoja/valores.ts'
import { SIGLAS, type Hoja, type Sigla } from '../hoja/tipos.ts'
import { porDadoDe } from './dadosPorNivel.ts'
import type { Efecto, Modificador, Que } from './tipos.ts'
/** Un efecto que está contando ahora mismo, y cuántas veces */
export type Activo = {
  nombre: string
  efecto: Efecto
  veces: number
  /** De qué modificador sale. Los fits y las cartas no tienen */
  id?: number
}
export type Combate = {
  valores: Valores
  /** Lo que ha cambiado cada estadística respecto a la hoja */
  cambios: Record<Sigla | 'ASPD' | 'MOV', number>
  activos: Activo[]
  /** En % */
  critico: number
  /** Cuánto multiplica un crítico: 2 es el doble */
  danoCritico: number
  tirada: number
  retirada: number
  porDado: number
}
/** Puntos de ASPD que da la Agilidad */
export function aspdPorAgilidad(agi: number) {
  if (agi < 200) return 1
  if (agi < 600) return Math.floor(agi / 200)
  if (agi < 1500) return Math.floor((agi - 600) / 300) + 3
  return Math.floor((agi - 1500) / 400) + 6
}
export const movimientoPorAgilidad = (agi: number) => Math.floor(agi / 300 + 3)
const leidas = new Map<string, Nodo>()
/** Un número tal cual o el resultado de una fórmula */
export function cuanto(cantidad: number | string, v: Valores) {
  if (typeof cantidad === 'number') return cantidad
  const arbol = leidas.get(cantidad) ?? leer(cantidad)
  leidas.set(cantidad, arbol)
  return calcular(arbol, v)
}
/** 1D6. Se tira en la calculadora, así que no se sabe cuánto vale hasta entonces */
export const tieneDados = (cantidad: number | string) =>
  typeof cantidad === 'string' && /\dd\d/i.test(cantidad)
/** Crece con cada ronda encendida o con cada carga */
export const crece = (e: Efecto) => e.cuando === 'ronda' || e.cuando === 'carga'
/** Los contadores y las opciones están encendidos si no valen 0 */
export const activo = (m: Modificador) =>
  m.control === 'contador' || m.control === 'opciones' ? m.valor > 0 : m.encendido
/** Lo que sale de un objeto solo cuenta con el objeto puesto */
export const disponible = (m: Modificador, { objetos }: Pick<Hoja, 'objetos'>) =>
  !m.objeto_id || objetos.some((o) => o.id === m.objeto_id && o.equipado)
export function encendidos(hoja: Hoja, mods: Modificador[], ronda: number): Activo[] {
  const turno = ronda % 2 ? 'impar' : 'par'
  const deModificadores = mods.flatMap((m) => {
    if (!activo(m) || !disponible(m, hoja)) return []
    // Si solo crecen algunos efectos, los demás cuentan una vez
    const mezcla = m.efectos.some(crece)
    const veces = (e: Efecto) =>
      m.control === 'contador' && (!mezcla || crece(e)) ? m.valor : 1
    return m.efectos
      .filter(
        (e) => !e.cuando || crece(e) || [turno, m.opciones[m.valor]].includes(e.cuando),
      )
      .map((efecto) => ({
        id: m.id,
        veces: veces(efecto),
        efecto,
        nombre: efecto.cuando === turno ? `${efecto.nombre}, ronda ${turno}` : m.nombre,
      }))
  })
  const deFits = hoja.fits.flatMap(({ fit }) =>
    (fit.bonos ?? []).map((efecto) => ({ nombre: fit.nombre, efecto, veces: 1 })),
  )
  const deCartas = hoja.objetos
    .filter((o) => o.equipado)
    .flatMap((o) => o.cartas)
    .flatMap((c) =>
      (c?.efectos ?? []).map((efecto) => ({
        nombre: c?.nombre ?? '',
        efecto,
        veces: 1,
      })),
    )
  const deSets = susConjuntos(hoja)
    .filter((c) => c.completo)
    .flatMap(({ nombre, efectos }) =>
      efectos.map((efecto) => ({ nombre, efecto, veces: 1 })),
    )
  return [...deModificadores, ...deFits, ...deCartas, ...deSets]
}
/** Sin ATK ni MATK */
const OCHO: Que[] = SIGLAS.slice(0, 8)
export function enCombate(hoja: Hoja, mods: Modificador[], ronda: number): Combate {
  const activos = encendidos(hoja, mods, ronda)
  const base = valoresDe(hoja)
  const v = { ...base }
  /** Todo lo que suma a algo. Los porcentajes se aplican al final */
  const mas = (que: Que, desde: number) => {
    let puntos = 0
    let porciento = 0
    for (const { efecto, veces } of activos) {
      const todas = efecto.que === 'TODAS' && OCHO.includes(que)
      if (efecto.que !== que && !todas) continue
      const n = cuanto(efecto.cantidad, v) * veces
      if (efecto.unidad === '%') porciento += n
      else puntos += n
    }
    return (desde + puntos) * (1 + porciento / 100)
  }
  const deLaHoja = { ...base }
  const nuevas = SIGLAS.map((s) => [s, mas(s, deLaHoja[s])] as const)
  Object.assign(v, Object.fromEntries(nuevas))
  if (hoja.ajustes.ataque === 'sigue') {
    v.ATK = v.STR + mas('ATK', 0)
    v.MATK = v.INT + mas('MATK', 0)
  }
  const altas = SIGLAS.slice(0, 8)
    .map((s) => v[s])
    .sort((a, b) => b - a)
  v.MAYOR = altas[0]
  v.SEGUNDA = altas[1]
  const sube = (f: (agi: number) => number) => f(v.AGI) - f(base.AGI)
  v.ASPD = mas('ASPD', base.ASPD + sube(aspdPorAgilidad))
  v.MOV = Math.floor(mas('MOV', base.MOV + sube(movimientoPorAgilidad)))
  v.DEF = mas('DEF', base.DEF)
  v.MDEF = mas('MDEF', base.MDEF)
  v.HPMAX = mas('HPMAX', base.HPMAX)
  v.SPMAX = mas('SPMAX', base.SPMAX)
  // Si el máximo crece, lo que tienes crece igual
  v.HP = base.HPMAX ? (base.HP * v.HPMAX) / base.HPMAX : 0
  v.SP = base.SPMAX ? (base.SP * v.SPMAX) / base.SPMAX : 0
  const cambio = (clave: string) => v[clave] - base[clave]
  return {
    valores: v,
    activos,
    cambios: {
      ...(Object.fromEntries(SIGLAS.map((s) => [s, cambio(s)])) as Record<
        Sigla,
        number
      >),
      ASPD: cambio('ASPD'),
      MOV: cambio('MOV'),
    },
    critico: mas('critico', hoja.ajustes.critico ?? 0),
    danoCritico: 2 + mas('dano_critico', 0) / 100,
    tirada: mas('tirada', 0),
    retirada: mas('retirada', 0),
    porDado: porDadoDe(hoja.nivel),
  }
}
