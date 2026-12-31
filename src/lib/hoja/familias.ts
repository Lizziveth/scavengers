import type { Hoja, Origen } from './tipos.ts'
/** Del primero al último: Elementalista, Natura, Neo Natura, Avatar */
export function camino(origen: Origen, todos: Origen[]): Origen[] {
  const pasos = [origen]
  const porId = new Map(todos.map((o) => [o.id, o]))
  let padre = porId.get(origen.padre_id ?? 0)
  while (padre && !pasos.includes(padre)) {
    pasos.unshift(padre)
    padre = porId.get(padre.padre_id ?? 0)
  }
  return pasos
}
/** Swordman, Crusader, Dark Crusader, Fallen Guard */
export function nombresDelCamino(origen: Origen, todos: Origen[]) {
  return camino(origen, todos)
    .map((o) => o.nombre_en ?? o.nombre)
    .join(', ')
}
/** Reparte una lista entre las clases y razas de la hoja, según de dónde venga */
export function porFamilia<T>(
  hoja: Pick<Hoja, 'origenes' | 'ajustes'>,
  todos: Origen[],
  lista: T[],
  origenDe: (x: T) => number | null,
) {
  const puestos = new Set(hoja.origenes.map((o) => o.origen.id))
  return hoja.origenes
    .map(({ origen }) => {
      // Si una clase de antes también está en la hoja, lo suyo va con ella
      const suyos = new Set(
        camino(origen, todos)
          .map((o) => o.id)
          .filter((id) => id === origen.id || !puestos.has(id)),
      )

      return {
        origen,
        rotulo: hoja.ajustes.rotulos?.[origen.slug] ?? origen.nombre,
        lista: lista.filter((x) => suyos.has(origenDe(x) ?? 0)),
      }
    })
    .filter((g) => g.lista.length)
}
