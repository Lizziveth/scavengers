import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import { pedirConjuntos } from './conjuntos.ts'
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
  | 'conjuntos'
> & {
  /** Su último cambio */
  actualizado: string
  perfil: { nombre: string } | null
  origenes: { origen: Pick<Origen, 'nombre' | 'tipo'> }[]
  objetos: Objeto[]
}
const CAMPOS = `id, dueno, slug, nombre, titulo, nivel, es_npc, imagen, oculta, stats,
recursos, ajustes, actualizado, perfil:perfiles(nombre),
origenes:personaje_origenes(origen:origenes(nombre, tipo)),
objetos:personaje_objetos(equipado, puesto, bonos, cartas,
objeto:objetos(slug, conjunto))`
/** Todos los personajes, en el orden de la galería. Los nuevos van al final */
export function usePersonajes() {
  return useSWR('personajes', async () => {
    const sets = pedirConjuntos()
    const { data, error } = await supabase
      .from('personajes')
      .select(CAMPOS)
      .order('id')
      .order('origen_id', { referencedTable: 'origenes' })
      .returns<EnLista[]>()
    if (error) throw error
    const conjuntos = await sets
    return data
      .map((p) => ({ ...p, conjuntos }))
      .sort((a, b) => (a.ajustes.orden ?? 999) - (b.ajustes.orden ?? 999))
  })
}
/** El nombre de la hoja en la que se creó algo de la wiki */
export function useCreadaEn(hoja: number | null) {
  const { data } = usePersonajes()
  return data?.find((p) => p.id === hoja)?.nombre
}

/** Archer, Hunter, Quincy. Sin nada elegido: [clase], [raza] */
export function clasesDe(p: EnLista) {
  const suyas = p.origenes.filter((o) => o.origen.tipo !== 'poder')
  const texto = suyas.map((o) => o.origen.nombre).join(', ') || '[clase], [raza]'
  return p.es_npc ? `NPC, ${texto}` : texto
}
/** Todavía no tiene estadísticas */
export const sinEmpezar = (p: Pick<Hoja, 'stats'>) => !Object.keys(p.stats).length
