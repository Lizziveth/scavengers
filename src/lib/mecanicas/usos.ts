import useSWR from 'swr'
import { ELEMENTOS, NATURALES } from '../elementos.ts'
import { supabase } from '../supabase.ts'
/** Cuándo puede usar un elementalista ese elemento. Lo decide el GM en su página */
export const USOS = {
  inicio: 'Puede usarlo desde el inicio',
  despues: 'Puede ganarlo después, no al crearse',
  no: 'No puede usarlo',
} as const
export type Uso = keyof typeof USOS
/** Solo se apunta lo que no es desde el inicio: { holy: 'no' } */
export type Usos = Record<string, Uso>
const LIBRES: Usos = {}
export const usoDe = (usos: Usos, elemento: string): Uso => usos[elemento] ?? 'inicio'
/** Los que se pueden escoger al crear un elementalista */
export const inicialesCon = (usos: Usos) => {
  const puede = (e: string) => usoDe(usos, e) === 'inicio'
  return {
    naturales: NATURALES.filter(puede),
    otros: ELEMENTOS.filter((e) => puede(e) && !NATURALES.includes(e)),
  }
}
export function useUsos() {
  const { data, mutate } = useSWR('usos-de-elementos', async () => {
    const { data, error } = await supabase
      .from('reglas')
      .select('valor')
      .eq('clave', 'elementos')
      .maybeSingle<{ valor: Usos }>()
    if (error) throw error
    return data?.valor ?? LIBRES
  })
  const usos = data ?? LIBRES
  /** Devuelve si se ha guardado */
  async function cambia(elemento: string, uso: Uso) {
    const valor = { ...usos, [elemento]: uso }
    mutate(valor, { revalidate: false })
    const { data: filas, error } = await supabase
      .from('reglas')
      .upsert({ clave: 'elementos', valor })
      .select()
    const bien = !error && filas.length > 0
    if (!bien) mutate()
    return bien
  }
  return { usos, cargado: !!data, cambia }
}
