import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import { ELEMENTOS } from './defensa.ts'
import { DANOS, ETIQUETAS } from './tipos.ts'
export type TipoNuevo = {
  id: number
  clase: 'ataque' | 'dano'
  clave: string
  nombre: string
}
/** Pide los tipos del Panel GM y los suma a las listas que ya usa la web */
export const useTipos = () =>
  useSWR('tipos', async () => {
    const { data, error } = await supabase
      .from('tipos')
      .select('*')
      .order('nombre')
      .returns<TipoNuevo[]>()
    if (error) throw error
    for (const { clase, clave, nombre } of data) {
      ETIQUETAS[clave] = nombre
      if (clase === 'ataque') continue
      // Un daño nuevo es también un elemento: se puede recibir y resistir
      ELEMENTOS[clave] = nombre
      DANOS[clave] = `De ${nombre.toLowerCase()}`
    }
    return data
  })
export function olvidaTipo(clave: string) {
  for (const lista of [ETIQUETAS, ELEMENTOS, DANOS]) delete lista[clave]
}
