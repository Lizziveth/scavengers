import { camino } from '../hoja/familias.ts'
import type { Hoja, Origen } from '../hoja/tipos.ts'
import { numero } from '../numeros.ts'
import { cuanto, enCombate } from './combate.ts'
import { trasLaRonda } from './pedir.ts'
import type { Modificador } from './tipos.ts'
import { barraDe, cambiar } from './vida.ts'
/** El nivel de la primera evolución */
const EVOLUCIONA = 30
/** ¿La clase de la que sale ha llegado ya a su primera evolución? */
function haEvolucionado(hoja: Hoja, origenes: Origen[], clase?: number | null) {
  return hoja.origenes.some(
    ({ origen }) =>
      camino(origen, origenes).some((o) => o.id === clase) &&
      (origenes.find((o) => o.id === origen.id)?.nivel ?? origen.nivel) >= EVOLUCIONA,
  )
}
/** Deja solo lo que cuenta: +10 antes de la primera evolución y 2 % después */
export function segunEvolucion(
  m: Modificador,
  hoja: Hoja,
  origenes: Origen[],
  clase?: number | null,
): Modificador {
  if (!m.efectos.some((e) => e.cuando === 'base' || e.cuando === 'evolucion')) return m
  const sobra = haEvolucionado(hoja, origenes, clase) ? 'base' : 'evolucion'
  const efectos = m.efectos
    .filter((e) => e.cuando !== sobra)
    .map(({ cuando, ...e }) =>
      /^(base|evolucion)$/.test(cuando ?? '') ? e : { ...e, cuando },
    )
  return { ...m, efectos }
}
const DAN = { vida_ronda: 'vida', sp_ronda: 'sp' } as const
/** La Vida y el SP que se recuperan al pasar de una ronda a otra, y qué los ha dado */
export function alPasar(hoja: Hoja, mods: Modificador[], desde: number, hasta: number) {
  let h = hoja
  let suyos = mods
  const quienes = new Set<string>()
  for (let ronda = desde; ronda < hasta; ronda++) {
    const combate = enCombate(h, suyos, ronda)
    for (const [que, cual] of Object.entries(DAN) as [
      keyof typeof DAN,
      'vida' | 'sp',
    ][]) {
      const { ahora, max } = barraDe(combate, cual)
      const dan = combate.activos.filter((a) => a.efecto.que === que)
      const suma = dan.reduce((total, { efecto, veces }) => {
        const n = cuanto(efecto.cantidad, combate.valores) * veces
        return total + (efecto.unidad === '%' ? (max * n) / 100 : n)
      }, 0)
      const gana = Math.round(Math.min(suma, max - ahora))
      if (!gana || (gana < 0 && !ahora)) continue
      dan.forEach((a) => quienes.add(a.nombre))
      h = { ...h, recursos: cambiar(h, combate, cual, gana) }
    }
    suyos = trasLaRonda(suyos, 1)
  }
  if (!quienes.size) return null
  const fin = enCombate(h, suyos, hasta)
  const inicio = enCombate(hoja, mods, desde)
  const partes = (['vida', 'sp'] as const).flatMap((cual) => {
    const [a, b] = [barraDe(inicio, cual).ahora, barraDe(fin, cual).ahora]
    const nombre = cual === 'vida' ? 'Vida' : (hoja.recursos.sp?.nombre ?? 'SP')
    return a === b ? [] : [`${nombre}, de ${numero(a)} a ${numero(b)}`]
  })
  return {
    recursos: h.recursos,
    texto: `${partes.join('. ')}. ${[...quienes].join(', ')}`,
  }
}
