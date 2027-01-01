import { puntosDeNivel } from './stats.ts'
import { SIGLAS, type Fit, type Hoja, type Sigla } from './tipos.ts'
const DE = 'Evolución de '
type DeHoja = Hoja['fits'][number]
type ConFits = Pick<Hoja, 'stats' | 'fits'>
const madreDe = (f: Fit) =>
  f.requisito?.startsWith(DE) ? f.requisito.slice(DE.length) : null

/** Un punto por cada 100 de Nivel, y otro si la base es un 20. Nada más cuenta */
export function puntosDeFit(stats: Hoja['stats'], s: Sigla) {
  if (s === 'ATK' || s === 'MATK') return 0
  const deNivel = Math.min(7, Math.floor(puntosDeNivel(stats, s) / 100))
  return deNivel + ((stats[s]?.base ?? 0) >= 20 ? 1 : 0)
}
/** Una evolución pide también lo anterior: peso 1, 1; peso 2, 1 + 2; peso 3, 1 + 2 + 3 */
export const coste = (peso: number) => (peso * (peso + 1)) / 2
/** "Orbe" o "Nivel 90" no gastan puntos. "300" o "20, 200, 500", sí */
const gasta = (f: DeHoja) => !f.requisito?.trim() || /^\d/.test(f.requisito.trim())
/** Lo que cuestan estos fits. Si están un fit y su evolución, solo la evolución */
function gastados(fits: Fit[]) {
  const porNombre = new Map(fits.map((f) => [f.nombre, f]))
  const incluidos = new Set<string>()
  for (const f of fits) {
    let madre = madreDe(f)
    while (madre && !incluidos.has(madre)) {
      incluidos.add(madre)
      const suya = porNombre.get(madre)
      madre = suya ? madreDe(suya) : null
    }
  }
  return fits
    .filter((f) => !incluidos.has(f.nombre))
    .reduce((suma, f) => suma + coste(f.peso ?? 1), 0)
}
const queGastan = (h: ConFits, s: Sigla) =>
  h.fits.filter((f) => f.fit.tipo === 'estadistica' && f.fit.stat === s && gasta(f))
/** Los puntos de fit que quedan en una estadística. En negativo, los que faltan */
export const fitsLibres = (h: ConFits, s: Sigla) =>
  puntosDeFit(h.stats, s) - gastados(queGastan(h, s).map((f) => f.fit))
/** Lo que costaría añadir este, con los que ya tiene */
export function costeDeAnadir(h: ConFits, f: Fit) {
  if (!f.stat) return 0
  const tiene = queGastan(h, f.stat).map((x) => x.fit)
  return gastados([...tiene, f]) - gastados(tiene)
}
/** Los puntos de fit libres de toda la hoja */
export const todosLosLibres = (h: ConFits) =>
  SIGLAS.reduce((suma, s) => suma + Math.max(0, fitsLibres(h, s)), 0)
/** "300": lo que gasta. Lo que se haya escrito distinto de un número se respeta */
export function etiquetaDeFit({ fit, requisito }: DeHoja) {
  const suya = requisito?.trim()
  if (fit.tipo !== 'estadistica' || (suya && !/^\d+$/.test(suya))) return requisito
  return fit.peso ? String(coste(fit.peso) * 100) : (suya ?? null)
}
