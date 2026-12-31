import useSWR from 'swr'
import { sinTildes } from '../formulas/piezas.ts'
import type { Hoja } from '../hoja/tipos.ts'
import { supabase } from '../supabase.ts'
import type { Rama } from './arbol.ts'
import type {
  Entrada,
  FitDeWiki,
  HabilidadDeWiki,
  ObjetoDeWiki,
  OrigenEntero,
  Pagina,
} from './tipos.ts'

type Respuesta<T> = PromiseLike<{ data: T | null; error: unknown }>
/** Pide algo y lo guarda con ese nombre. Con null, todavía no pregunta */
export function usePide<T>(clave: unknown[] | null, orden: () => Respuesta<T>) {
  return useSWR(clave, async () => {
    const { data, error } = await orden()
    if (error) throw error
    return data as T
  })
}
export const tabla = (nombre: string) => supabase.from(nombre).select('*')
export const useClasesYRazas = () =>
  usePide(['clases-y-razas'], () =>
    tabla('origenes').order('orden').order('id').returns<OrigenEntero[]>(),
  )
export const useRamasOcultas = () =>
  usePide(['ramas-ocultas'], () => tabla('ramas_ocultas').returns<Rama[]>())
const enOrden = (a: Pagina, b: Pagina) =>
  a.orden - b.orden || a.nombre.localeCompare(b.nombre, 'es')
export const usePaginas = (tipo: Pagina['tipo']) =>
  usePide(['paginas', tipo], async () => {
    const respuesta = await tabla('paginas').eq('tipo', tipo).returns<Pagina[]>()
    respuesta.data?.sort(enOrden)
    return respuesta
  })
export const useFitsDeWiki = () =>
  usePide(['fits-de-wiki'], () => tabla('fits').order('id').returns<FitDeWiki[]>())
export const useHabilidadesDeWiki = () =>
  usePide(['habilidades-de-wiki'], () =>
    tabla('habilidades').order('id').returns<HabilidadDeWiki[]>(),
  )
export const useObjetosDeWiki = () =>
  usePide(['objetos'], () =>
    tabla('objetos').order('orden').order('id').returns<ObjetoDeWiki[]>(),
  )
export const useRecuentos = () =>
  usePide(['recuentos'], () =>
    tabla('recuentos').returns<{ que: string; count: number }[]>(),
  )
/** Lo que se llama así. Primero estados y términos; después, lo demás */
export const useEntrada = (nombre: string | null) =>
  usePide(nombre ? ['entrada', nombre] : null, () =>
    tabla('indice')
      .eq('clave', sinTildes(nombre ?? ''))
      .order('sitio')
      .limit(1)
      .returns<Entrada[]>(),
  )
/** Varias cosas del mismo tipo, por su nombre */
export const useVarias = (tipo: Entrada['tipo'], nombres: string[]) =>
  usePide(nombres.length ? ['varias', tipo, ...nombres] : null, () =>
    tabla('indice').eq('tipo', tipo).in('nombre', nombres).returns<Entrada[]>(),
  )
export function useBusqueda(texto: string) {
  const palabras = sinTildes(texto).split(/\s+/).filter(Boolean)
  return usePide(palabras.length ? ['busqueda', ...palabras] : null, () =>
    palabras
      .reduce(
        // % y _ significan "cualquier cosa" en una búsqueda: aquí son letras normales
        (q, p) => q.ilike('busca', `%${p.replace(/[%_\\]/g, '\\$&')}%`),
        tabla('indice'),
      )
      .order('sitio')
      .order('nombre')
      .limit(200)
      .returns<Entrada[]>(),
  )
}
export type Llevado = {
  personaje: Pick<Hoja, 'slug' | 'nombre' | 'titulo' | 'nivel' | 'imagen'>
}
/** Quién tiene un objeto en su hoja */
export const useQuienLoLleva = (objeto?: number) =>
  usePide(objeto ? ['quien-lo-lleva', objeto] : null, () =>
    supabase
      .from('personaje_objetos')
      .select('personaje:personajes(slug, nombre, titulo, nivel, imagen)')
      .eq('objeto_id', objeto ?? 0)
      .order('id')
      .returns<Llevado[]>(),
  )
