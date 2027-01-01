import type { Hoja } from './tipos.ts'
/** Puntos de CNS puestos hasta el 30, del 31 al 60, del 61 al 89 y desde el 90 */
export type Tramos = [number, number, number, number]
type ConCNS = Pick<Hoja, 'stats' | 'ajustes' | 'nivel'>
/** Con 700 puntos puestos, subir 1 cuesta 20, y da esto de Vida */
const TOPE = 700
const DESPUES = 2000
const MAXIMO_DEL_90 = 50_000
const tramoDe = (nivel: number) =>
  nivel <= 30 ? 0 : nivel <= 60 ? 1 : nivel < 90 ? 2 : 3
export const puntosDeCNS = ({ stats }: Pick<Hoja, 'stats'>) =>
  Math.min(TOPE, stats.CNS?.nivel ?? 0)
const suma = (t: number[]) => t.reduce((a, b) => a + b, 0)

/** Los puntos nuevos van al tramo del nivel que tiene. Los que se quitan, del último */
export function reparte(antes: Tramos, puntos: number, nivel: number): Tramos {
  const t: Tramos = [...antes]
  let quedan = puntos - suma(t)
  if (quedan > 0) t[tramoDe(nivel)] += quedan
  for (let i = 3; i >= 0 && quedan < 0; i--) {
    const quita = Math.min(t[i], -quedan)
    t[i] -= quita
    quedan += quita
  }
  return t
}
/** Los guardados. Si no hay, todos en el tramo de su nivel */
export const tramosDe = (h: ConCNS): Tramos =>
  h.ajustes.constitucion ?? reparte([0, 0, 0, 0], puntosDeCNS(h), h.nivel)

/** Lo que da la Constitución, y por qué */
export function vidaDeCNS(h: ConCNS) {
  const t = tramosDe(h)
  const al60 = t[0] + t[1]
  const al90 = al60 + t[2]
  const llega60 = al60 >= 400
  const llega90 = al90 >= 650
  // Sin el mínimo, el punto vale lo mismo que en el tramo de antes
  const del61 = llega60 ? 100 : 10
  const vale: Tramos = [1, 10, del61, llega90 ? 1000 : del61]
  const da = t.map((n, i) => n * vale[i])
  if (llega90) da[3] = Math.min(MAXIMO_DEL_90, da[3])
  const extra = Math.floor((h.stats.CNS?.de20 ?? 0) / 20)
  const aMano = !!h.ajustes.constitucionAMano
  return {
    tramos: t,
    vale,
    da,
    extra,
    deExtra: extra * DESPUES,
    total: aMano ? 0 : suma(da) + extra * DESPUES,
    faltan: puntosDeCNS(h) - suma(t),
    avisos: [
      t[2] > 0 &&
        !llega60 &&
        `Del 61 al 89 valen 10 y no 100: hacen falta 400 puntos al nivel 60, y hay ${al60}.`,
      t[3] > 0 &&
        !llega90 &&
        `Desde el 90 valen ${del61} y no 1.000: hacen falta 650 puntos al nivel 90, y hay ${al90}.`,
    ].filter((x) => x !== false),
  }
}
