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
  const stats = { ...hoja.stats }
  for (const s of SIGLAS) {
    if (!n(s)) continue
    const p = { ...PARTES, ...stats[s] }
    stats[s] = { ...p, evo: p.evo + n(s) }
  }
  const { vida, sp } = hoja.recursos
  const recursos = { ...hoja.recursos, vida: con(vida, 'HP'), sp: con(sp, 'SP') }
  return { ...hoja, stats, recursos }
}

/** Suma lo que dan estas clases y lo apunta, para poder quitarlo después */
export function ganaClases(hoja: DeClase, pasos: Origen[]): DeClase {
  let queda = hoja
  for (const p of pasos) {
    const bonos: Bonos = { ...p.bonos }
    if (!p.nivel && p.porNivel && !queda.recursos.vida?.base) {
      bonos.baseHP = AL_EMPEZAR + (p.porNivel.HP ?? 0)
      bonos.baseSP = AL_EMPEZAR + (p.porNivel.SP ?? 0)
    }
    if (!Object.keys(bonos).length) continue
    const evos = { ...queda.ajustes.evos, [p.slug]: bonos }
    queda = { ...suma(queda, bonos, 1), ajustes: { ...queda.ajustes, evos } }
  }
  return queda
}

/** Resta lo que se apuntó al ganarlas. Lo escrito a mano no se toca */
export function pierdeClases(hoja: DeClase, pasos: Origen[]): DeClase {
  let queda = hoja
  for (const { slug } of pasos) {
    const { [slug]: bonos, ...evos } = queda.ajustes.evos ?? {}
    if (!bonos) continue
    queda = { ...suma(queda, bonos, -1), ajustes: { ...queda.ajustes, evos } }
  }
  return queda
}

/** Los caminos de sus clases, del que da la Vida y el SP al que menos */
export function caminosDeClase(hoja: Hoja, todos: Origen[]) {
  const suyos = hoja.origenes
    .filter((o) => o.origen.tipo === 'clase')
    .map((o) => camino(o.origen, todos))
  const cuenta = (c: Origen[]) => Number(c[0].slug === hoja.ajustes.principal)
  return suyos.sort((a, b) => cuenta(b) - cuenta(a) || b.length - a.length)
}

/** La Vida y el SP de unos niveles. Cada uno lo da la evolución que se tenía en él */
export function dePorNivel(pasos: Origen[], desde: number, hasta: number) {
  const [menos, mas] = desde < hasta ? [desde, hasta] : [hasta, desde]
  const signo = desde < hasta ? 1 : -1
  const total = { HP: 0, SP: 0 }
  const faltan = new Set<string>()
  for (let n = menos + 1; n <= mas; n++) {
    const hechos = pasos.filter((p) => p.nivel < n)
    for (const que of ['HP', 'SP'] as const) {
      // Si la wiki no lo dice, sigue lo de la clase anterior
      const sabe = hechos.findLast((p) => p.porNivel?.[que] !== undefined)
      total[que] += (sabe?.porNivel?.[que] ?? 0) * signo
      const ultima = hechos.at(-1)
      if (ultima && ultima !== sabe) faltan.add(ultima.nombre)
    }
  }
  return { ...total, faltan: [...faltan] }
}
