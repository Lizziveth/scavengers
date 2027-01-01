import { GODLIKE } from '../mecanicas/arbol.ts'
import { camino } from './familias.ts'
import {
  SIGLAS,
  type Bonos,
  type Hoja,
  type Origen,
  type Partes,
  type Recurso,
} from './tipos.ts'

/** Lo que cambia en una hoja al ganar o perder una clase */
export type DeClase = Pick<Hoja, 'stats' | 'recursos' | 'ajustes'>
const RECURSO: Recurso = { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 }
const PARTES: Partes = { base: 0, nivel: 0, evo: 0, bonos: 0 }
/** Todos empiezan con 100, más lo que da su clase en un nivel */
const AL_EMPEZAR = 100

function suma(hoja: DeClase, bonos: Bonos, signo: 1 | -1): DeClase {
  const n = (clave: string) =>
    typeof bonos[clave] === 'number' ? bonos[clave] * signo : 0
  const con = (r: Recurso = RECURSO, que: 'HP' | 'SP'): Recurso => {
    const [evo, base] = [n(que), n(`base${que}`)]
    return {
      ...r,
      evo: r.evo + evo,
      base: r.base + base,
      ahora: Math.max(0, r.ahora + evo + base),
    }
  }
  // Cada punto de Inteligencia es 1 de SP
  const deINT = n('INT') * (hoja.stats.INT?.factor ?? 1)
  const stats = { ...hoja.stats }
  for (const s of SIGLAS) {
    if (!n(s)) continue
    const p = { ...PARTES, ...stats[s] }
    stats[s] = { ...p, evo: p.evo + n(s) }
  }
  const { vida, sp } = hoja.recursos
  const suyo = con(sp, 'SP')
  const recursos = {
    ...hoja.recursos,
    vida: con(vida, 'HP'),
    sp: { ...suyo, ahora: Math.max(0, suyo.ahora + deINT) },
  }
  return { ...hoja, stats, recursos }
}

/** Suma lo que dan estas clases y lo apunta, para poder quitarlo después */
function ganaClases(hoja: DeClase, pasos: Origen[]): DeClase {
  let queda = hoja
  for (const p of pasos) {
    const bonos: Bonos = { ...p.bonos }
    if (!p.nivel && !queda.recursos.vida?.base) {
      bonos.baseHP = AL_EMPEZAR + (p.porNivel?.HP ?? 0)
      bonos.baseSP = AL_EMPEZAR + (p.porNivel?.SP ?? 0)
    }
    if (!Object.keys(bonos).length) continue
    const evos = { ...queda.ajustes.evos, [p.slug]: bonos }
    queda = { ...suma(queda, bonos, 1), ajustes: { ...queda.ajustes, evos } }
  }
  return queda
}
/** Resta lo que se apuntó al ganarlas. Lo escrito a mano no se toca */
function pierdeClases(hoja: DeClase, pasos: Origen[]): DeClase {
  let queda = hoja
  for (const { slug } of pasos) {
    const { [slug]: bonos, ...evos } = queda.ajustes.evos ?? {}
    if (!bonos) continue
    queda = { ...suma(queda, bonos, -1), ajustes: { ...queda.ajustes, evos } }
  }
  return queda
}
/** Deja la Vida y el SP de los niveles en estos números */
function ponNiveles(hoja: DeClase, da: { HP: number; SP: number }): DeClase {
  const con = (r: Recurso = RECURSO, nivel: number): Recurso => ({
    ...r,
    nivel,
    ahora: Math.max(0, r.ahora + nivel - r.nivel),
  })
  const { vida, sp } = hoja.recursos
  const recursos = { ...hoja.recursos, vida: con(vida, da.HP), sp: con(sp, da.SP) }
  return { ...hoja, recursos }
}

/** Los caminos de sus clases. El primero es el de la principal */
export function caminosDeClase(hoja: Hoja, todos: Origen[]) {
  const { principal } = hoja.ajustes
  const suyos = hoja.origenes
    .filter((o) => o.origen.tipo === 'clase')
    .map(({ origen }) => camino(todos.find((o) => o.id === origen.id) ?? origen, todos))
  const esPrincipal = (c: Origen[]) =>
    c.at(-1)?.slug === principal ? 2 : Number(c.some((o) => o.slug === principal))
  return (
    suyos
      // Archer y Hunter a la vez son un solo camino, el de Hunter
      .filter((c) => !suyos.some((otro) => otro !== c && otro.includes(c.at(-1)!)))
      .sort((a, b) => esPrincipal(b) - esPrincipal(a) || b.length - a.length)
  )
}

/** Si la base la puso la web. En las hojas pasadas del Excel, los números son a mano */
export const esAutomatica = (hoja: DeClase, pasos: Origen[] = []) =>
  !!hoja.ajustes.evos?.[pasos[0]?.slug]

/** Si dos hojas tienen lo mismo de sus clases: base, niveles y bonos */
export function mismosNumeros(a: DeClase, b: DeClase) {
  const numeros = ({ stats, recursos }: DeClase) => [
    ...[recursos.vida, recursos.sp].flatMap((r) => [r?.base, r?.nivel, r?.evo]),
    ...SIGLAS.map((s) => stats[s]?.evo),
  ]
  const otros = numeros(b)
  return numeros(a).every((n, i) => (n ?? 0) === (otros[i] ?? 0))
}
/** La primera clase: su base, los niveles que ya tenga y sus bonos */
export function primeraClase(hoja: DeClase, pasos: Origen[], nivel: number): DeClase {
  const ajustes = { ...hoja.ajustes, principal: pasos.at(-1)?.slug }
  const { vida, sp } = hoja.recursos
  const sinNiveles = !vida?.nivel && !sp?.nivel
  const con = sinNiveles ? ponNiveles(hoja, dePorNivel(pasos, 1, nivel)) : hoja
  return ganaClases({ ...con, ajustes }, pasos)
}
/** La principal evoluciona: se suman los bonos de los pasos nuevos */
export function sumaBonos(hoja: DeClase, antes: Origen[], pasos: Origen[]): DeClase {
  const ajustes = { ...hoja.ajustes, principal: pasos.at(-1)?.slug }
  return ganaClases(
    { ...hoja, ajustes },
    pasos.filter((p) => !antes.includes(p)),
  )
}
/** Si evoluciona tarde, lo que cambian los niveles que ya había subido */
export function atrasados(hoja: Hoja, antes: Origen[], pasos: Origen[]) {
  if (!esAutomatica(hoja, antes)) return { HP: 0, SP: 0 }
  const [era, es] = [antes, pasos].map((c) => dePorNivel(c, 1, hoja.nivel))
  return { HP: es.HP - era.HP, SP: es.SP - era.SP }
}
/** Evoluciona sin subir de nivel */
export function evoluciona(hoja: Hoja, antes: Origen[], pasos: Origen[]): DeClase {
  const { HP, SP } = atrasados(hoja, antes, pasos)
  const { vida, sp } = hoja.recursos
  const da = { HP: (vida?.nivel ?? 0) + HP, SP: (sp?.nivel ?? 0) + SP }
  return sumaBonos(ponNiveles(hoja, da), antes, pasos)
}
/** En qué puede convertirse una clase al llegar a un nivel. Las godlike, a mano */
export const evolucionesDe = (de: Origen, nivel: number, todos: Origen[]) =>
  todos.filter(
    (o) =>
      o.padre_id === de.id &&
      o.tipo === 'clase' &&
      o.nivel > de.nivel &&
      o.nivel < GODLIKE &&
      o.nivel <= nivel,
  )
/** Otra pasa a ser la principal, o ninguna. Solo cuenta una: lo de la anterior se va */
export function cambiaPrincipal(
  hoja: Hoja,
  antes: Origen[],
  pasos: Origen[] = [],
): DeClase {
  const ajustes = { ...hoja.ajustes, principal: pasos.at(-1)?.slug }
  if (!esAutomatica(hoja, antes)) {
    return pasos.length
      ? { ...hoja, ajustes }
      : pierdeClases({ ...hoja, ajustes }, antes)
  }
  const sin = ponNiveles(pierdeClases({ ...hoja, ajustes }, antes), { HP: 0, SP: 0 })
  return pasos.length ? primeraClase(sin, pasos, hoja.nivel) : sin
}

/** La Vida y el SP de unos niveles. Cada uno lo da la evolución que se tenía en él */
export function dePorNivel(pasos: Origen[], desde: number, hasta: number) {
  const [menos, mas] = desde < hasta ? [desde, hasta] : [hasta, desde]
  const signo = desde < hasta ? 1 : -1
  const total = { HP: 0, SP: 0 }
  const tramos = new Map<Origen, { niveles: number; HP: number; SP: number }>()
  for (let n = menos + 1; n <= mas; n++) {
    const hechos = pasos.filter((p) => p.nivel < n)
    const ultima = hechos.at(-1)
    if (!ultima) continue
    // Si la wiki no lo dice, sigue lo de la clase anterior
    const da = (que: 'HP' | 'SP') =>
      hechos.findLast((p) => p.porNivel?.[que] !== undefined)?.porNivel?.[que] ?? 0
    const [HP, SP] = [da('HP'), da('SP')]
    total.HP += HP * signo
    total.SP += SP * signo
    tramos.set(ultima, { niveles: (tramos.get(ultima)?.niveles ?? 0) + 1, HP, SP })
  }
  return { ...total, tramos: [...tramos] }
}
