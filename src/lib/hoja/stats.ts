import { deConjuntos } from './conjuntos.ts'
import { vidaDeCNS } from './constitucion.ts'
import {
  SIGLAS,
  type Hoja,
  type Objeto,
  type Partes,
  type Recurso,
  type Sigla,
} from './tipos.ts'
type ConStats = Pick<Hoja, 'stats' | 'objetos' | 'conjuntos'>
const SIN_NADA: Recurso = { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 }
const VACIA: Partes = { base: 0, nivel: 0, evo: 0, bonos: 0 }
/** En estas, 1 punto de estadística cuesta 10 */
const DE_DIEZ: Sigla[] = ['LCK', 'CHR', 'SAB']
const ARMAS = ['Arma principal', 'Segunda mano']
const suma = (lista: number[]) => lista.reduce((total, n) => total + n, 0)
/** Lo que da el equipo puesto. Los porcentajes van como texto y no se suman */
export function delEquipo(objetos: Objeto[], clave: string) {
  return suma(
    objetos.map((o) => {
      const n = o.equipado ? o.bonos[clave] : 0
      return typeof n === 'number' ? n : 0
    }),
  )
}
/** Cada número de la tabla de Básico, en edición */
export function partesDe(h: ConStats, s: Sigla) {
  const p = { ...VACIA, ...h.stats[s] }
  const cuentan = h.objetos.filter((o) => !o.bonos.noSuma)
  const esArma = (o: Objeto) => ARMAS.includes(o.puesto ?? '')
  return {
    ...p,
    de20: p.de20 ?? 0,
    factor: p.factor ?? 1,
    equipo:
      delEquipo(
        cuentan.filter((o) => !esArma(o)),
        s,
      ) + deConjuntos(h, s),
    armas: delEquipo(cuentan.filter(esArma), s),
  }
}
export function total(h: ConStats & Pick<Hoja, 'ajustes'>, s: Sigla): number {
  if (h.ajustes.ataque === 'sigue') {
    if (s === 'ATK') return total(h, 'STR')
    if (s === 'MATK') return total(h, 'INT')
  }
  const p = partesDe(h, s)
  const nivel = puntosDeNivel(h.stats, s)
  const todo = p.base + nivel + p.evo + p.bonos + p.equipo + p.armas + p.de20 / 20
  return todo * p.factor
}
/** Lo que dan las piezas puestas y los sets completos */
const deLoPuesto = (h: Pick<Hoja, 'objetos' | 'conjuntos'>, clave: string) =>
  delEquipo(h.objetos, clave) + deConjuntos(h, clave)
/** DEF, MDEF, ASPD… Lo que tiene la hoja más lo que da el equipo */
export function secundarias(h: Hoja) {
  return {
    DEF: deLoPuesto(h, 'DEF'),
    MDEF: deLoPuesto(h, 'MDEF'),
    ASPD: (h.ajustes.aspd ?? 0) + deLoPuesto(h, 'ASPD'),
    Movimiento: (h.ajustes.movimiento ?? 0) + deLoPuesto(h, 'MOV'),
    Crítico: h.ajustes.critico ?? 0,
  }
}
/** Cuántos puntos cuesta subir 1 */
export function coste(s: Sigla) {
  return DE_DIEZ.includes(s) ? 10 : 1
}
/** Lo que suman los puntos repartidos. En Suerte, 1.040 puntos son 104 */
export function puntosDeNivel(stats: Hoja['stats'], s: Sigla) {
  return (stats[s]?.nivel ?? 0) / coste(s)
}
/** Un fit libre por cada 100 puntos de nivel que se cruzan, por estadística */
export function fitsGanados(antes: Hoja['stats'], despues: Hoja['stats']) {
  const centenas = (stats: Hoja['stats'], s: Sigla) =>
    Math.floor(puntosDeNivel(stats, s) / 100)
  return SIGLAS.flatMap((s) =>
    Array<Sigla>(Math.max(0, centenas(despues, s) - centenas(antes, s))).fill(s),
  )
}
/** Vida o SP cuando están llenos */
export type ConVida = ConStats & Pick<Hoja, 'recursos' | 'ajustes' | 'nivel'>
/** La Constitución da Vida, y cada punto de Inteligencia, 1 de SP */
export const deStats = (h: ConVida, que: 'vida' | 'sp') =>
  que === 'vida' ? vidaDeCNS(h).total : total(h, 'INT')
export function maximo(h: ConVida, que: 'vida' | 'sp') {
  const r = h.recursos[que] ?? SIN_NADA
  const equipo = deLoPuesto(h, que === 'vida' ? 'HP' : 'SP')
  return r.base + r.nivel + r.evo + r.extra + equipo + deStats(h, que)
}
/** Lo que sube o baja el máximo por las estadísticas, también en lo que queda */
export function conDeStats(antes: Hoja, ahora: Hoja): Hoja['recursos'] {
  const recursos = { ...ahora.recursos }
  for (const que of ['vida', 'sp'] as const) {
    const sube = deStats(ahora, que) - deStats(antes, que)
    if (!sube) continue
    const r = recursos[que] ?? SIN_NADA
    const queda = Math.min(maximo(ahora, que), r.ahora + sube)
    recursos[que] = { ...r, ahora: Math.max(0, queda) }
  }
  return recursos
}
export function puntosRepartidos(stats: Hoja['stats']) {
  return suma(Object.values(stats).map((p) => p.nivel + (p.de20 ?? 0)))
}
