import type { Golpe, Hoja } from '../hoja/tipos.ts'
import { numero } from '../numeros.ts'
import { cuanto, type Combate } from './combate.ts'
/** Una sola cosa que protege: de qué, cómo se llama y cuánto, en % */
export type Fuente = { de: string; nombre: string; n: number }
/** Ninguna reducción pasa de aquí */
export const TOPE = 90
export const CLASES = { fisica: 'Físico', magica: 'Mágico' }
export const ALCANCES = { cuerpo: 'Cuerpo a cuerpo', distancia: 'A distancia' }
export const FORMAS: Record<string, string> = {
  desgarrante: 'Desgarrante',
  perforante: 'Perforante',
  contundente: 'Contundente',
}
/** A estos les afecta la resistencia a todos los elementos */
export const ELEMENTOS: Record<string, string> = {
  fuego: 'Fuego',
  agua: 'Agua',
  viento: 'Viento',
  tierra: 'Tierra',
  rayo: 'Electricidad',
  planta: 'Planta',
  luz: 'Luz',
  oscuridad: 'Oscuridad',
  veneno: 'Veneno',
  estelar: 'Estelar',
  gravedad: 'Gravedad',
  tiempo: 'Tiempo',
}
/** Y a estos no: cada uno va por su cuenta */
export const OTROS_TIPOS: Record<string, string> = {
  sombra: 'Sombra',
  espiritual: 'Espiritual',
  demoniaca: 'Demoníaco',
  maldito: 'Maldito',
  sagrada: 'Sagrado',
}
export const SIN_GOLPE: Golpe = {
  cuanto: 0,
  clase: 'fisica',
  alcance: 'cuerpo',
  elementos: ['', ''],
  forma: '',
}
/** Todo lo que protege ahora mismo */
export function fuentesDe(hoja: Hoja, { activos, valores }: Combate): Fuente[] {
  if (activos.some((a) => a.efecto.que === 'sin_defensa')) return []
  const llevas = (nombre?: string) =>
    !nombre || hoja.objetos.some((o) => o.equipado && o.nombre === nombre)
  return [
    // 100 puntos de DEF dan un 1 %
    { de: 'fisica', nombre: 'Defensa', n: valores.DEF / 100 },
    { de: 'magica', nombre: 'Defensa mágica', n: valores.MDEF / 100 },
    ...activos
      .filter((a) => a.efecto.que === 'reduccion')
      .map(({ efecto: e, nombre, veces }) => ({
        de: e.de ?? 'general',
        nombre,
        n: cuanto(e.cantidad, valores) * veces,
      })),
    ...(hoja.ajustes.reducciones ?? [])
      .filter((r) => llevas(r.objeto))
      .map((r) => ({ de: r.de, nombre: r.nombre, n: r.cantidad })),
  ]
}
const entre = (fuentes: Fuente[], cuales: string[]) =>
  fuentes.filter((f) => cuales.includes(f.de))
/** Cuánto reducen juntas, sin pasar del tope */
export const reduce = (fuentes: Fuente[], ...cuales: string[]) =>
  Math.min(
    TOPE,
    entre(fuentes, cuales).reduce((n, f) => n + f.n, 0),
  )
export type PasoDeGolpe = {
  titulo: string
  detalle: string
  /** Lo que reduce, en % */
  n: number
  queda: number
}
export type Recibido = {
  pasos: PasoDeGolpe[]
  queda: number
  /** Las reducciones que han contado: fisica, general, oscuridad… */
  usadas: string[]
}
/** Quita los decimales que sobran: 69 %, 12,5 % */
export const enPorciento = (n: number) => `${numero(n, 1)} %`
const nombres = (lista: Fuente[]) =>
  [...new Set(lista.map((f) => f.nombre))].join(', ') || 'Sin resistencia'
export function recibir(g: Golpe, fuentes: Fuente[], combate: Combate): Recibido {
  const { activos, valores } = combate
  const pasos: PasoDeGolpe[] = []
  const usadas: string[] = []
  let queda = g.cuanto
  const anade = (titulo: string, detalle: string, n: number) => {
    queda *= 1 - n / 100
    pasos.push({ titulo, detalle, n, queda })
  }
  // Lo primero: el golpe llega doblado o partido
  const { por = 1 } = g
  if (por !== 1) {
    anade('Elemento', por > 1 ? 'El doble' : 'La mitad', 100 - por * 100)
  }
  const minimo = activos.find(
    (a) => a.efecto.que === 'umbral' && a.efecto.de === g.clase,
  )
  const umbral = minimo ? cuanto(minimo.efecto.cantidad, valores) : 0
  if (minimo && queda > 0 && queda <= umbral) {
    anade(minimo.nombre, `No pasa de ${numero(umbral)}`, 100)
    return { pasos, queda, usadas }
  }
  // Perforante y Contundente ignoran la Defensa y las resistencias, no los fallos
  const ignora = g.forma === 'perforante' || g.forma === 'contundente'
  const base = [g.clase, 'general']
  if (ignora) {
    anade('Defensa', `${FORMAS[g.forma]} la ignora`, 0)
  } else {
    const de = (cual: string) => enPorciento(reduce(fuentes, cual))
    const suya = g.clase === 'fisica' ? 'Física' : 'Mágica'
    anade(
      'Defensa',
      `${suya} ${de(g.clase)}, General ${de('general')}`,
      reduce(fuentes, ...base),
    )
    usadas.push(...base)
  }
  for (const e of g.elementos.filter(Boolean)) {
    const suyas = entre(fuentes, [e]).filter((f) => f.n && (!ignora || f.n < 0))
    const deTodos = ignora || !ELEMENTOS[e] ? [] : entre(fuentes, ['elemental'])
    const n = reduce([...suyas, ...deTodos], e, 'elemental')
    const partes = [
      deTodos.length && `Elemental ${enPorciento(reduce(deTodos, 'elemental'))}`,
      ...suyas.map((f) => `${f.nombre} ${enPorciento(f.n)}`),
    ]
    anade(
      ELEMENTOS[e] ?? OTROS_TIPOS[e] ?? e,
      suyas.length ? partes.filter(Boolean).join(', ') : nombres(deTodos),
      n,
    )
    if (deTodos.length) usadas.push('elemental')
    if (suyas.length) usadas.push(e)
  }
  for (const cual of [g.forma, g.alcance]) {
    const suyas = entre(fuentes, [cual]).filter((f) => f.n)
    if (!cual || (cual === g.alcance && !suyas.length)) continue
    const titulo = FORMAS[cual] ?? ALCANCES[g.alcance]
    anade(titulo, nombres(suyas), reduce(suyas, cual))
    if (suyas.length) usadas.push(cual)
  }
  return { pasos, queda, usadas }
}
