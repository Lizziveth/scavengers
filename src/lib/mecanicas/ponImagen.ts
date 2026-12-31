import { useSWRConfig } from 'swr'
import { useAvisar } from '../avisos.ts'
import { useQuien } from '../quien.ts'
import { supabase } from '../supabase.ts'
const LISTAS = { origenes: 'clases-y-razas', objetos: 'objetos' }
/** Cambia la imagen de una clase, una raza o un objeto. Solo existe para el GM */
export function usePonImagen(tabla: keyof typeof LISTAS) {
  const { esGM } = useQuien()
  const avisar = useAvisar()
  const { mutate } = useSWRConfig()
  if (!esGM) return undefined
  return (id: number) => async (imagen: string) => {
    const { error } = await supabase.from(tabla).update({ imagen }).eq('id', id)
    if (error) avisar({ tipo: 'mal', texto: 'No se ha podido guardar la imagen.' })
    else await mutate([LISTAS[tabla]])
  }
}
