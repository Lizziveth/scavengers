import { useMemo } from 'react'
import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import { pedirConjuntos } from './conjuntos.ts'
import { deSusElementos } from './elementalista.ts'
import { unir, type FilaDeHoja } from './habilidades.ts'
import type { Fit, Hoja, Objeto, Origen, Tipo } from './tipos.ts'
const ORIGEN = `id, slug, tipo, nombre, nombre_en, padre_id, nivel,
porNivel:ficha->porNivel, bonos:ficha->bonos`
const FIT = '*'
/** La hoja y todo lo que cuelga de ella, en una sola pregunta */
const HOJA = `*,
objetos:personaje_objetos(*, objeto:objetos(slug, nombre, puesto, conjunto,
efecto, bonos, imagen)),
companeros:personaje_textos(id, titulo, contenido, orden, datos),
origenes:personaje_origenes(nivel, experiencia, origen:origenes(${ORIGEN})),
fits:personaje_fits(requisito, efecto, fit:fits(${FIT})),
habilidades:personaje_habilidades(origen_id)`
async function pedirHoja([, slug]: [string, string]) {
  const sets = pedirConjuntos()
  const { data, error } = await supabase
    .from('personajes')
    .select(HOJA)
    .eq('slug', slug)
    .eq('companeros.tipo', 'companero')
    .neq('habilidades.donde', 'calculadora')
    .order('orden', { referencedTable: 'companeros' })
    .order('id', { referencedTable: 'objetos' })
    .order('origen_id', { referencedTable: 'origenes' })
    .order('fit_id', { referencedTable: 'fits' })
    .maybeSingle<Hoja>()
  if (error) throw error
  return data && { ...data, conjuntos: await sets }
}
export function useHoja(slug: string) {
  return useSWR(['hoja', slug] as [string, string], pedirHoja)
}
type DeClase = {
  id: number
  nombre: string
  tipo: Tipo
  elemento: string | null
  etiquetas: string[]
}
/** Las habilidades de unas clases. Con la lista vacía no pregunta nada */
export function useHabilidadesDe(origenes: number[]) {
  const clave = origenes.length ? ['habilidades-de', ...origenes] : null
  return useSWR(clave, async () => {
    const { data, error } = await supabase
      .from('habilidades')
      .select('id, nombre, tipo, elemento, etiquetas')
      .in('origen_id', origenes)
      .order('id')
      .returns<DeClase[]>()
    if (error) throw error
    return data
  })
}
const DE_MECANICAS = `id, creada_en, nombre, nombre_en, tipo, efecto, coste, elemento,
formula, formula_estado, critico, datos, etiquetas`
/** Todas las de una hoja, con lo de Mecánicas y lo cambiado ya unido */
export function useHabilidades(personaje: number | null) {
  return useSWR(personaje === null ? null : ['habilidades', personaje], async () => {
    const { data, error } = await supabase
      .from('personaje_habilidades')
      .select(`*, base:habilidades(${DE_MECANICAS})`)
      .eq('personaje_id', personaje)
      .order('orden')
      .order('id')
      .returns<FilaDeHoja[]>()
    if (error) throw error
    return data.map(unir)
  })
}
/** Las que se ven en la hoja: de las de elementalista, solo las de sus elementos.
 * Las otras siguen guardadas, y salen al ganar su elemento */
export function useSusHabilidades(hoja: Hoja, haceFalta = true) {
  const pedidas = useHabilidades(haceFalta ? hoja.id : null)
  const { data: origenes } = useOrigenes()
  const data = useMemo(
    () => pedidas.data && origenes && deSusElementos(hoja, origenes, pedidas.data),
    [hoja, origenes, pedidas.data],
  )
  return { ...pedidas, data }
}
export type DeCatalogo = Pick<Objeto, 'id' | 'nombre' | 'puesto' | 'bonos'> & {
  slug: string
  conjunto: string | null
  ranuras: number
}
/** Los objetos de Mecánicas. Solo los pide si hacen falta */
export function useObjetos(hacenFalta: boolean) {
  return useSWR(hacenFalta ? 'objetos-para-copiar' : null, async () => {
    const { data, error } = await supabase
      .from('objetos')
      .select('id, slug, nombre, puesto, conjunto, bonos, ranuras')
      .order('nombre')
      .returns<DeCatalogo[]>()
    if (error) throw error
    return data
  })
}
/** Los fits de un tipo que hay en Mecánicas */
export function useFits(tipo: Fit['tipo']) {
  return useSWR(['fits', tipo], async () => {
    const { data, error } = await supabase
      .from('fits')
      .select(FIT)
      .eq('tipo', tipo)
      .order('nombre')
      .returns<Fit[]>()
    if (error) throw error
    return data
  })
}
/** Los fits de unas clases o razas. Con la lista vacía no pregunta nada */
export function useFitsDe(origenes: number[]) {
  const clave = origenes.length ? ['fits-de', ...origenes] : null
  return useSWR(clave, async () => {
    const { data, error } = await supabase
      .from('fits')
      .select(FIT)
      .in('origen_id', origenes)
      .order('nombre')
      .returns<Fit[]>()
    if (error) throw error
    return data
  })
}
/** Todas las clases, razas y poderes. Hacen falta para saber de dónde viene cada una */
export function useOrigenes() {
  return useSWR('origenes', async () => {
    const { data, error } = await supabase
      .from('origenes')
      .select(ORIGEN)
      .order('id')
      .returns<Origen[]>()
    if (error) throw error
    return data
  })
}
