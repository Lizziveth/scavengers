import type { Valores } from '../formulas/piezas.ts'
import { SIGLAS } from '../hoja/tipos.ts'
import { conSigno, numero } from '../numeros.ts'
import { cuanto, type Activo } from './combate.ts'
import { DANOS, ETIQUETAS } from './tipos.ts'
import type { Ambito, Efecto, Modificador } from './tipos.ts'
const NOMBRES: Record<string, string> = {
  dano: 'de daño',
  suma: 'de daño a cada ataque',
  base: 'a la base',
  aparte: 'de daño aparte',
  critico: 'de crítico',
  dano_critico: 'de daño crítico',
  tirada: 'a tus tiradas',
  retirada: 'a la retirada de dado',
  HPMAX: 'de Vida máxima',
  SPMAX: 'de SP máximo',
  vida_ronda: 'de Vida por ronda',
  sp_ronda: 'de SP por ronda',
  MOV: 'de movimiento',
  escudo: 'de escudo',
  reduccion: 'de daño recibido',
}
export function dondeAfecta(a?: Ambito) {
  if (!a) return ''
  if (a.habilidad) return ` en ${a.habilidad}`
  if (a.grupo) return ` en ${a.grupo}`
  if (a.origen) return ` en ${a.origen}`
  return a.etiquetas
    ? ` en ${a.etiquetas.map((e) => ETIQUETAS[e] ?? e).join(' y ')}`
    : ''
}
/** +15 % de daño en Tierra y obsidiana */
export function describir(e: Efecto, valores?: Valores) {
  const n =
    typeof e.cantidad === 'number' || valores ? cuanto(e.cantidad, valores ?? {}) : null
  const cuantia =
    n === null ? String(e.cantidad) : conSigno(e.que === 'reduccion' ? -n : n)
  if (e.que === 'sin_defensa') return 'Tus defensas bajan a 0'
  if (e.que === 'reduccion' && e.de && e.de !== 'general') {
    return `${cuantia} % de daño ${DANOS[e.de]?.toLowerCase() ?? e.de}`
  }
  const nombre = NOMBRES[e.que] ?? e.que
  return `${cuantia}${e.unidad ? ' %' : ''} ${nombre}${dondeAfecta(e.ambito)}`
}
/** Lo que hace un modificador, esté encendido o no */
export function resumenDe(m: Modificador, valores: Valores) {
  const texto = m.detalle || m.efectos.map((e) => describir(e, valores)).join(', ')
  return m.rondas ? `${texto}. ${m.rondas} rondas` : texto
}
/** Lo que se lee bajo el nombre en la calculadora */
export function textoDe(m: Modificador, activos: Activo[], valores: Valores) {
  const cuenta = m.encendido && m.rondas
  const quedan = m.quedan === 1 ? 'Queda 1 ronda' : `Quedan ${m.quedan} rondas`
  if (m.control !== 'automatica') {
    const [solo, otro] = m.efectos
    const da = solo?.que === 'escudo' && !otro && typeof solo.cantidad === 'string'
    const texto =
      (m.detalle || m.efectos.map((e) => describir(e, valores)).join(', ')) +
      (da ? `, ${numero(cuanto(solo.cantidad, valores))}` : '')

    return cuenta ? `${texto}. ${quedan}` : texto
  }
  // Los automáticos dicen lo que hacen en esta ronda
  const ahora = activos.filter((a) => a.id === m.id)
  const [primero] = ahora
  if (!primero?.efecto.nombre) return m.detalle ?? ''
  const hace = ahora.map((a) => describir(a.efecto, valores)).join(', ')
  const turno = primero.efecto.cuando === 'par' ? 'pares' : 'impares'
  return `${primero.efecto.nombre}: ${hace} en rondas ${turno}`
}
/** +15 %, −25 % o +1.135 */
export const textoDeCambio = (c: { n: number; unidad?: '%' } | null) =>
  c ? conSigno(c.n) + (c.unidad ? ' %' : '') : ''
/** En qué filtro sale: Daño, Defensa, o Stats y tiradas */
export function claseDe(m: Modificador) {
  const que = m.efectos.map((e) => e.que)
  const stats: string[] = [...SIGLAS, 'ASPD', 'MOV', 'critico', 'tirada', 'retirada']
  return {
    dano: que.some((q) =>
      ['dano', 'suma', 'base', 'aparte', 'dano_critico'].includes(q),
    ),
    defensa: que.some((q) =>
      ['reduccion', 'escudo', 'sin_defensa', 'DEF', 'MDEF', 'HPMAX', 'SPMAX'].includes(
        q,
      ),
    ),
    stats: que.some((q) => stats.includes(q)),
    rondas: que.some((q) => q === 'vida_ronda' || q === 'sp_ronda'),
  }
}
