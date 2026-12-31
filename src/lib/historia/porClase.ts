import type { EnLista } from '../hoja/lista.ts'
import { baseDe } from '../mecanicas/origenes.ts'
import type { OrigenEntero } from '../mecanicas/tipos.ts'
/** Cuántos personajes hay de cada clase básica, de más a menos. Sin NPC */
export function porClase(personajes: EnLista[], origenes: OrigenEntero[]) {
  const cuenta = new Map<string, number>()
  for (const p of personajes) {
    if (p.es_npc) continue
    const suyas = p.origenes.flatMap(({ origen }) => {
      const clase = origenes.find(
        (o) => o.tipo === 'clase' && o.nombre === origen.nombre,
      )
      return clase ? [baseDe(clase, origenes).nombre] : []
    })
    for (const nombre of new Set(suyas)) {
      cuenta.set(nombre, (cuenta.get(nombre) ?? 0) + 1)
    }
  }
  return [...cuenta].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0], 'es'))
}
