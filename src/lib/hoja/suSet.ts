import { useSWRConfig } from 'swr'
import { aSlug } from '../slug.ts'
import { supabase } from '../supabase.ts'
import type { Hoja, Objeto } from './tipos.ts'
type Guardado = Omit<Objeto, 'objeto'> & { objeto_id: number | null }
/** Dice de qué set es un objeto. Se apunta en su página de Mecánicas, así que vale
 * para todos los que lo tienen. Si el set no existe, la base de datos lo crea */
export function usePonSet(hoja: Hoja) {
  const { mutate } = useSWRConfig()
  async function pon(objeto: Objeto | undefined, conjunto: string | null) {
    const suyos = supabase
      .from('personaje_objetos')
      .select('*')
      .eq('personaje_id', hoja.id)
    // Sin objeto, el que se acaba de crear
    const { data } = await (objeto ? suyos.eq('id', objeto.id) : suyos)
      .order('id', { ascending: false })
      .limit(1)
      .returns<Guardado[]>()
    const o = data?.[0]
    if (!o) return false
    const objetos = supabase.from('objetos')
    if (o.objeto_id) {
      const r = await objetos.update({ conjunto }).eq('id', o.objeto_id).select('id')
      return !r.error && r.data.length > 0
    }
    // Todavía no está en Mecánicas. Si la hoja está oculta, su página también
    const { nombre, bonos, efecto, imagen } = o
    const nuevo = await objetos
      .insert({
        slug: `${aSlug(nombre)}-${o.id}`,
        nombre,
        puesto: o.puesto?.replace(/ \d$/, '') ?? null,
        ranuras: o.cartas.length,
        bonos,
        efecto,
        imagen,
        conjunto,
        creada_en: hoja.id,
        oculta: hoja.oculta,
      })
      .select('id')
      .single<{ id: number }>()
    if (nuevo.error) return false
    const r = await supabase
      .from('personaje_objetos')
      .update({ objeto_id: nuevo.data.id })
      .eq('id', o.id)
    return !r.error
  }
  return async (objeto: Objeto | undefined, conjunto: string | null) => {
    const bien = await pon(objeto, conjunto)
    await mutate(() => true)
    return bien
  }
}
