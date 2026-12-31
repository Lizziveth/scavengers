import { useSWRConfig } from 'swr'
import { useAvisar } from '../avisos.ts'
import { supabase } from '../supabase.ts'
import type { Hoja } from './tipos.ts'
/** Los campos que son columnas de la tabla personajes */
export type Cambios = Partial<
  Pick<
    Hoja,
    | 'nombre'
    | 'titulo'
    | 'apodo'
    | 'nivel'
    | 'es_npc'
    | 'imagen'
    | 'oculta'
    | 'identidad'
    | 'stats'
    | 'recursos'
    | 'ajustes'
  >
>
export function useGuardarHoja(hoja: Hoja) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  return async function guardar(cambios: Cambios): Promise<boolean> {
    const clave = ['hoja', hoja.slug]
    await mutate(clave, { ...hoja, ...cambios }, { revalidate: false })
    const { data, error } = await supabase
      .from('personajes')
      .update(cambios)
      .eq('id', hoja.id)
      .select('id')
    if (!error && data.length) {
      mutate('personajes')
      return true
    }
    await mutate(clave)
    avisar({
      tipo: 'mal',
      texto: 'No se ha guardado la hoja',
      accion: 'Reintentar',
      alPulsar: () => guardar(cambios),
    })
    return false
  }
}
