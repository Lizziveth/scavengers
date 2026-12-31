import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import type { TipoDeHabilidad } from '../tipos.ts'
export type Pendiente = {
  id: number
  nombre: string
  tipo: TipoDeHabilidad
  efecto: string
  critico: boolean
  origen: { nombre: string; slug: string }
}
export function usePendientes() {
  return useSWR('formulas-pendientes', async () => {
    const { data, error } = await supabase
      .from('habilidades')
      .select('id, nombre, tipo, efecto, critico, origen:origenes(nombre, slug)')
      .eq('formula_estado', 'pendiente')
      .order('id')
      .returns<Pendiente[]>()
    if (error) throw error
    return data
  })
}
/** Con fórmula queda lista. Sin ella, se apunta que no lleva */
export async function completar(id: number, formula: string | null, critico: boolean) {
  const { data, error } = await supabase
    .from('habilidades')
    .update({ formula, critico, formula_estado: formula ? 'lista' : 'no_lleva' })
    .eq('id', id)
    .select('id')
  return !error && data.length > 0
}
