import type { Hoja } from '../hoja/tipos.ts'
import { maximo } from '../hoja/stats.ts'
import { cuanto, type Combate } from './combate.ts'
import { ESCUDOS, type Escudo } from './tipos.ts'
export type Recursos = Hoja['recursos']
type ConRecursos = Pick<Hoja, 'recursos' | 'objetos' | 'conjuntos'>
export type Barra = 'vida' | 'sp'
export const CUALES = Object.keys(ESCUDOS) as Escudo[]
/** Lo que queda de cada escudo: lo que dan los modificadores más lo puesto a mano */
export function escudosDe({ recursos }: ConRecursos, { activos, valores }: Combate) {
  const queda = (cual: Escudo) => {
    const { puesto = 0, gastado = 0 } = recursos.escudos?.[cual] ?? {}
    const dado = activos
      .filter((a) => a.efecto.que === 'escudo' && (a.efecto.de ?? 'clase') === cual)
      .reduce((n, a) => n + cuanto(a.efecto.cantidad, valores) * a.veces, 0)
    return Math.max(0, dado + puesto - gastado)
  }
  return Object.fromEntries(CUALES.map((c) => [c, queda(c)])) as Record<Escudo, number>
}
const CLAVES = { vida: ['HP', 'HPMAX'], sp: ['SP', 'SPMAX'] } as const
/** Lo que hay y el máximo, con lo que está encendido */
export function barraDe({ valores }: Combate, cual: Barra) {
  const [ahora, max] = CLAVES[cual]
  return { ahora: Math.round(valores[ahora]), max: Math.round(valores[max]) }
}
/** Pone la Vida o el SP en n. Si algo dobla el máximo, se guarda sin doblar */
function pone(hoja: ConRecursos, c: Combate, cual: Barra, n: number): Recursos {
  const { max } = barraDe(c, cual)
  const suya = hoja.recursos[cual]
  if (!suya || !max) return hoja.recursos
  const veces = max / maximo(hoja, cual)
  const ahora = Math.min(max, Math.max(0, n)) / veces
  return { ...hoja.recursos, [cual]: { ...suya, ahora } }
}
export function cambiar(hoja: ConRecursos, c: Combate, cual: Barra, n: number) {
  const { ahora, max } = barraDe(c, cual)
  const nuevos = pone(hoja, c, cual, ahora + n)
  if (cual === 'sp' || n <= 0) return nuevos
  // Curarse por encima del máximo no cuenta como curado
  return { ...nuevos, curado: (nuevos.curado ?? 0) + Math.min(n, max - ahora) }
}
/** Reparte un golpe: cuánto va a los escudos y cuánto llega a la Vida */
export function repartir(hoja: ConRecursos, c: Combate, golpe: number) {
  const hay = escudosDe(hoja, c)
  let queda = golpe
  const gasta = CUALES.map((cual) => {
    const suyo = Math.min(queda, hay[cual])
    queda -= suyo
    return [cual, suyo] as const
  })
  return { gasta, aLaVida: Math.min(queda, barraDe(c, 'vida').ahora) }
}
export function golpear(hoja: ConRecursos, c: Combate, golpe: number): Recursos {
  const { gasta, aLaVida } = repartir(hoja, c, golpe)
  const nuevos = pone(hoja, c, 'vida', barraDe(c, 'vida').ahora - aLaVida)
  const escudos = { ...nuevos.escudos }
  for (const [cual, n] of gasta) {
    const antes = escudos[cual]
    if (n) escudos[cual] = { ...antes, gastado: (antes?.gastado ?? 0) + n }
  }
  return { ...nuevos, escudos, recibido: (nuevos.recibido ?? 0) + golpe }
}
/** Empieza otro combate: nada recibido, nada curado y los escudos enteros */
export function empezar({ recursos }: ConRecursos): Recursos {
  const escudos = Object.fromEntries(
    CUALES.map((c) => [c, { puesto: recursos.escudos?.[c]?.puesto ?? 0 }]),
  )
  return { ...recursos, escudos, recibido: 0, curado: 0 }
}
