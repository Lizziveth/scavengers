/** Lo mínimo para colocar una evolución en el árbol */
export type Rama = {
  id: number
  padre_id: number | null
  otro_padre_id: number | null
  nivel: number
  orden: number
  /** Las secretas no lo traen */
  nombre?: string
  slug?: string
  oculta?: boolean
}
/** Cada columna del árbol. La última evolución va aparte, a la derecha */
export const NIVELES = [30, 60, 100, 150]
export const GODLIKE = 200
export type Nodo = {
  rama: Rama
  columna: number
  /** La fila. Con dos hijas, queda a media altura: 0,5 */
  fila: number
  /** La columna de la que le llega un brazo. Sin bifurcación, vacía */
  desde: number | null
  /** Hasta qué columna llega su línea, y si ahí se bifurca */
  hasta: number | null
  bifurca: boolean
  hijas: Nodo[]
}
/** Una línea vertical, de una fila a otra */
export type Tronco = { columna: number; de: number; a: number }
export type Arbol = {
  nodos: Nodo[]
  troncos: Tronco[]
  filas: number
  /** La última evolución, si la hay */
  godlike?: Rama
  /** Cuántas ramas hay, sin contar las secretas */
  ramas: number
}
const porOrden = (a: Rama, b: Rama) => a.orden - b.orden || a.id - b.id
const columnaDe = (nivel: number) =>
  Math.max(
    0,
    NIVELES.findLastIndex((n) => nivel >= n),
  )
export function haceArbol(base: Rama & { expandida?: boolean }, todas: Rama[]): Arbol {
  const nodos: Nodo[] = []
  const troncos: Tronco[] = []
  let filas = 0
  const suyas = todas.filter((r) => r.padre_id !== null).sort(porOrden)
  // Una evolución solo cuelga de otra de menos nivel. Así no hay vueltas sin fin
  const hijasDe = (r: Rama) =>
    suyas.filter((h) => h.padre_id === r.id && h.nivel > r.nivel && h.nivel < GODLIKE)
  const godlike = suyas.find((r) => r.padre_id === base.id && r.nivel >= GODLIKE)
  // Cada una va al menos una columna después de su madre: 90 tras 70, y no encima
  function coloca(rama: Rama, desde = 0): Nodo {
    // Las de los jugadores tienen sus propios niveles: cuenta qué evolución es
    const suya = base.expandida ? 0 : columnaDe(rama.nivel)
    const columna = Math.min(NIVELES.length - 1, Math.max(desde, suya))
    const nodo: Nodo = {
      rama,
      columna,
      fila: 0,
      desde: null,
      hasta: godlike ? NIVELES.length : null,
      bifurca: false,
      hijas: [],
    }
    nodos.push(nodo)
    nodo.hijas = hijasDe(rama).map((h) => coloca(h, columna + 1))
    // Va a media altura entre su primera hija y la última. Sin hijas, fila nueva
    const [primera, ultima] = [nodo.hijas[0], nodo.hijas.at(-1)]
    nodo.fila = primera && ultima ? (primera.fila + ultima.fila) / 2 : filas++
    return nodo
  }
  hijasDe(base).forEach((h) => coloca(h))
  for (const madre of nodos) {
    // A una hija también se puede llegar desde otra madre
    const otras = nodos.filter((n) => n.rama.otro_padre_id === madre.rama.id)
    const llegan = [...madre.hijas, ...otras]
    if (!llegan.length) continue
    const columna = Math.min(...llegan.map((h) => h.columna))
    const alturas = [madre.fila, ...llegan.map((h) => h.fila)]
    madre.hasta = columna
    madre.bifurca = alturas.some((f) => f !== madre.fila)
    if (!madre.bifurca) continue
    troncos.push({ columna, de: Math.min(...alturas), a: Math.max(...alturas) })
    for (const hija of llegan) hija.desde = columna
  }
  const enteras = nodos.filter(
    ({ hijas, rama }) => !hijas.length && rama.nombre && !rama.oculta,
  )
  return { nodos, troncos, filas, godlike, ramas: enteras.length }
}
/** La elegida, las que llevan a ella y las que salen de ella */
export function caminoDe(elegida: Rama | undefined, { nodos }: Arbol) {
  const camino = new Set<number>()
  if (!elegida) return camino
  const madre = new Map(nodos.map((n) => [n.rama.id, n.rama.padre_id]))
  let id: number | null | undefined = elegida.id
  while (id && !camino.has(id)) {
    camino.add(id)
    id = madre.get(id)
  }
  // En nodos, cada madre va antes que sus hijas
  const bajan = new Set([elegida.id])
  for (const { rama } of nodos) {
    if (!rama.padre_id || !bajan.has(rama.padre_id)) continue
    bajan.add(rama.id)
    camino.add(rama.id)
  }
  return camino
}
