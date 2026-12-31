import { SIGLAS, type Hoja, type Objeto, type Partes, type Sigla } from './tipos.ts'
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
export function partesDe(h: Pick<Hoja, 'stats' | 'objetos'>, s: Sigla) {
  const p = { ...VACIA, ...h.stats[s] }
  const cuentan = h.objetos.filter((o) => !o.bonos.noSuma)
  const esArma = (o: Objeto) => ARMAS.includes(o.puesto ?? '')
  return {
    ...p,
    de20: p.de20 ?? 0,
    factor: p.factor ?? 1,
    equipo: delEquipo(
      cuentan.filter((o) => !esArma(o)),
      s,
    ),
    armas: delEquipo(cuentan.filter(esArma), s),
  }
}
export function total(
  h: Pick<Hoja, 'stats' | 'objetos' | 'ajustes'>,
  s: Sigla,
): number {
  if (h.ajustes.ataque === 'sigue') {
    if (s === 'ATK') return total(h, 'STR')
    if (s === 'MATK') return total(h, 'INT')
  }
  const p = partesDe(h, s)
  const nivel = puntosDeNivel(h.stats, s)
  const todo = p.base + nivel + p.evo + p.bonos + p.equipo + p.armas + p.de20 / 20
  return todo * p.factor
}
/** DEF, MDEF, ASPD… Lo que tiene la hoja más lo que da el equipo */
export function secundarias({ ajustes, objetos }: Hoja) {
  return {
    DEF: delEquipo(objetos, 'DEF'),
    MDEF: delEquipo(objetos, 'MDEF'),
    ASPD: (ajustes.aspd ?? 0) + delEquipo(objetos, 'ASPD'),
    Movimiento: (ajustes.movimiento ?? 0) + delEquipo(objetos, 'MOV'),
    Crítico: ajustes.critico ?? 0,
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
export function maximo(h: Pick<Hoja, 'recursos' | 'objetos'>, que: 'vida' | 'sp') {
  const r = h.recursos[que]
  if (!r) return 0
  const equipo = delEquipo(h.objetos, que === 'vida' ? 'HP' : 'SP')
  return r.base + r.nivel + r.evo + r.extra + equipo
}
export function puntosRepartidos(stats: Hoja['stats']) {
  return suma(Object.values(stats).map((p) => p.nivel + (p.de20 ?? 0)))
}
