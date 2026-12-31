import type { EnLista } from '../hoja/lista.ts'
import type { OrigenEntero } from './tipos.ts'
/** La clase de la que sale una evolución. La de Hunter es Archer */
export function baseDe(o: OrigenEntero, todos: OrigenEntero[]): OrigenEntero {
  const madre = todos.find((x) => x.id === o.padre_id && x.nivel < o.nivel)
  return madre ? baseDe(madre, todos) : o
}
/** La primera clase del primer personaje de esta persona */
export function claseDe(
  perfil: string | undefined,
  personajes: EnLista[],
  todos: OrigenEntero[],
) {
  const suyo = personajes.find((p) => p.dueno === perfil && !p.es_npc)
  const clase = suyo?.origenes.find((o) => o.origen.tipo === 'clase')?.origen
  const entera = todos.find((o) => o.tipo === 'clase' && o.nombre === clase?.nombre)
  return perfil && entera ? baseDe(entera, todos) : undefined
}
