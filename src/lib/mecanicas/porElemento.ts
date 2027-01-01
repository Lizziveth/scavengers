import { elementosDeHabilidad } from '../hoja/elementalista.ts'
import type { FitDeWiki, HabilidadDeWiki } from './tipos.ts'
export type DeUnElemento = {
  clave: string
  fits: FitDeWiki[]
  habilidades: HabilidadDeWiki[]
}
type Base = Omit<DeUnElemento, 'clave'> & { aMano: FitDeWiki[] }
/** Separa lo de todos de lo de cada elemento. Sin fits de ningún elemento, la clase no
 * va por elementos y se queda todo junto */
export function separaPorElemento(fits: FitDeWiki[], habilidades: HabilidadDeWiki[]) {
  const deFit = (f: FitDeWiki) =>
    elementosDeHabilidad({ elemento: f.elemento ?? null, etiquetas: [] })
  const aMano = fits.filter((f) => f.a_mano)
  const delaClase = fits.filter((f) => !f.a_mano)
  const claves = new Set(delaClase.flatMap(deFit))
  if (!claves.size) {
    const base: Base = { fits: delaClase, habilidades, aMano }
    return { base, grupos: [] as DeUnElemento[] }
  }
  habilidades.flatMap(elementosDeHabilidad).forEach((e) => claves.add(e))
  const base: Base = {
    fits: delaClase.filter((f) => !deFit(f).length),
    habilidades: habilidades.filter((h) => !elementosDeHabilidad(h).length),
    aMano,
  }
  const grupos = [...claves].map((clave) => ({
    clave,
    fits: delaClase.filter((f) => deFit(f).includes(clave)),
    habilidades: habilidades.filter((h) => elementosDeHabilidad(h).includes(clave)),
  }))
  return { base, grupos }
}
