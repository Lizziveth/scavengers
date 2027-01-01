import useSWR from 'swr'
import type { Efecto } from '../calculadora/tipos.ts'
import { supabase } from '../supabase.ts'
import type { Bonos, Hoja } from './tipos.ts'
export type Conjunto = {
  id: number
  nombre: string
  efecto: string
  bonos: Bonos
  efectos: Efecto[]
  /** Los nombres de sus cartas, si es de cartas */
  cartas: string[]
  /** Cuántos objetos de Mecánicas son suyos */
  piezas: number
  /** Cuántas hay que llevar para que cuente. null: todas */
  pide?: number | null
  oculta: boolean
}
export async function pedirConjuntos() {
  const { data, error } = await supabase.from('sets').select('*').returns<Conjunto[]>()
  if (error) throw error
  return data
}
export const useConjuntos = () => useSWR('conjuntos', pedirConjuntos)
type ConEquipo = Pick<Hoja, 'objetos' | 'conjuntos'>
/** Los sets de los que lleva algo puesto. Completo: lleva las piezas que pide */
export function susConjuntos({ objetos, conjuntos }: ConEquipo) {
  const puestos = objetos.filter((o) => o.equipado)
  return conjuntos.flatMap((c) => {
    const suyos = puestos.filter((o) => o.objeto?.conjunto === c.nombre)
    // Dos piezas iguales cuentan una vez
    const piezas = new Set(suyos.map((o) => o.objeto?.slug)).size
    const cartas = c.cartas.filter((nombre) =>
      puestos.some((o) => o.cartas.some((carta) => carta?.nombre === nombre)),
    ).length
    const tiene = piezas + cartas
    const total = c.pide ?? c.piezas + c.cartas.length
    return tiene ? [{ ...c, tiene, total, completo: tiene >= total }] : []
  })
}
/** Lo que suman a STR, HP, DEF… los sets completos */
export function deConjuntos(hoja: ConEquipo, clave: string) {
  const suman = susConjuntos(hoja).map((c) => (c.completo ? c.bonos[clave] : 0))
  return suman.reduce<number>((n, x) => n + (typeof x === 'number' ? x : 0), 0)
}
