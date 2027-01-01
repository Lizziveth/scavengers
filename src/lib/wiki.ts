import { useSWRConfig } from 'swr'
import { useAvisar } from './avisos.ts'
import { supabase } from './supabase.ts'
export type TablaDeWiki =
  | 'origenes'
  | 'habilidades'
  | 'fits'
  | 'objetos'
  | 'conjuntos'
  | 'tipos'
  | 'paginas'
  | 'sesiones'
  | 'mundo'
  | 'cronica'
const REPETIDO = '23505'
/** Otra tabla lo necesita: una clase o un fit que alguien tiene en su hoja */
const EN_USO = '23503'
export function useWiki(tabla: TablaDeWiki) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  /** Lo guardado puede salir en muchas páginas: se vuelve a pedir todo lo que se ve */
  const refresca = () => mutate(() => true)
  /** Crea si no hay id. Devuelve la fila, o null si no se ha podido */
  async function guarda<T extends { id: number }>(
    id: number | null,
    datos: object,
    nombre: string,
    aviso = `Guardado: ${nombre}`,
  ): Promise<T | null> {
    const suya = supabase.from(tabla)
    const { data, error } = await (
      id ? suya.update(datos).eq('id', id) : suya.insert(datos)
    ).select()
    if (error || !data.length) {
      const texto =
        error?.code === REPETIDO
          ? `Ya hay otro que se llama ${nombre}`
          : `No se ha guardado ${nombre}. Vuelve a intentarlo`
      avisar({ tipo: 'mal', texto })
      return null
    }
    await refresca()
    avisar({ tipo: 'bien', texto: aviso })
    return data[0] as T
  }
  async function borra(id: number, nombre: string) {
    const { data, error } = await supabase
      .from(tabla)
      .delete()
      .eq('id', id)
      .select('id')
    if (error || !data.length) {
      const texto =
        error?.code === EN_USO
          ? `${nombre} está en la hoja de alguien. Quítalo antes de ahí`
          : `No se ha borrado ${nombre}`
      avisar({ tipo: 'mal', texto })
      return false
    }
    await refresca()
    avisar({ tipo: 'bien', texto: `Borrado: ${nombre}` })
    return true
  }
  return { guarda, borra }
}
