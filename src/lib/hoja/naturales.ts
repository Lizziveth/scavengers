import type { Fit } from './tipos.ts'
const DE = 'Evolución de '
/** Cada fit natural seguido de sus evoluciones: Cocina, Cocina Media, Cocina Avanzada */
export function porEvolucion<T extends Fit>(fits: T[]): T[] {
  const porNombre = new Map(fits.map((f) => [f.nombre, f]))
  function linea(f: T): string[] {
    const pasos = [f.nombre]
    let antes = f.requisito?.startsWith(DE) && f.requisito.slice(DE.length)
    while (antes && !pasos.includes(antes)) {
      pasos.unshift(antes)
      const requisito = porNombre.get(antes)?.requisito
      antes = requisito?.startsWith(DE) && requisito.slice(DE.length)
    }
    return pasos
  }
  return fits
    .map((f) => ({ f, pasos: linea(f) }))
    .sort((a, b) => {
      const i = a.pasos.findIndex((paso, n) => paso !== b.pasos[n])
      // Si uno es el principio del otro, va primero
      if (i < 0 || !b.pasos[i]) return a.pasos.length - b.pasos.length
      return a.pasos[i].localeCompare(b.pasos[i], 'es')
    })
    .map(({ f }) => f)
}
