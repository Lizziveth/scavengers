import useSWR from 'swr'
import { supabase } from '../supabase.ts'
/** Desde ese nivel, cada punto de un dado vale por tanto */
export type Tramo = { desde: number; por: number }
/** Los de la regla, hasta que llegan los del Panel GM */
let tramos: Tramo[] = [
  { desde: 1, por: 1 },
  { desde: 30, por: 10 },
  { desde: 60, por: 100 },
  { desde: 100, por: 1000 },
]
export const ordenados = (lista: Tramo[]) => lista.toSorted((a, b) => a.desde - b.desde)
/** Nivel 49 → 10 */
export const porDadoDe = (nivel: number, lista = tramos) =>
  ordenados(lista).findLast((t) => t.desde <= nivel)?.por ?? 1
/** La regla del Panel GM. Vale para todas las hojas */
export const useTramosDeDado = () =>
  useSWR('tramos-de-dado', async () => {
    const { data, error } = await supabase
      .from('reglas')
      .select('valor')
      .eq('clave', 'dados')
      .maybeSingle<{ valor: Tramo[] }>()
    if (error) throw error
    if (data?.valor.length) tramos = data.valor
    return tramos
  })
export async function guardaTramos(valor: Tramo[]) {
  const { data, error } = await supabase
    .from('reglas')
    .upsert({ clave: 'dados', valor: ordenados(valor) })
    .select()
  return !error && data.length > 0
}
