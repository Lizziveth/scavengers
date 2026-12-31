import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import type { Hoja, Objeto, Origen } from './tipos.ts'
export type EnLista = Pick<
  Hoja,
  | 'id'
  | 'dueno'
  | 'slug'
  | 'nombre'
  | 'titulo'
  | 'nivel'
  | 'es_npc'
  | 'imagen'
  | 'oculta'
  | 'stats'
  | 'recursos'
  | 'ajustes'
> & {
  perfil: { nombre: string } | null
  origenes: { origen: Pick<Origen, 'nombre' | 'tipo'> }[]
  objetos: Objeto[]
}
const CAMPOS = `id, dueno, slug, nombre, titulo, nivel, es_npc, imagen, oculta, stats,
recursos, ajustes, perfil:perfiles(nombre),
origenes:personaje_origenes(origen:origenes(nombre, tipo)),
objetos:personaje_objetos(equipado, puesto, bonos)`
/** Todos los personajes, en el orden de la galería. Los nuevos van al final */
export function usePersonajes() {
  return useSWR('personajes', async () => {
    const { data, error } = await supabase
      .from('personajes')
      .select(CAMPOS)
      .order('id')
      .order('origen_id', { referencedTable: 'origenes' })
      .returns<EnLista[]>()
    if (error) throw error
    return data.sort((a, b) => (a.ajustes.orden ?? 999) - (b.ajustes.orden ?? 999))
  })
}
/** Archer, Hunter, Quincy. Sin nada elegido: [clase], [raza] */
export function clasesDe(p: EnLista) {
  const suyas = p.origenes.filter((o) => o.origen.tipo !== 'poder')
  const texto = suyas.map((o) => o.origen.nombre).join(', ') || '[clase], [raza]'
  return p.es_npc ? `NPC, ${texto}` : texto
}
/** Todavía no tiene estadísticas */
export const sinEmpezar = (p: Pick<Hoja, 'stats'>) => !Object.keys(p.stats).length
