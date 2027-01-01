import { tabla, usePide } from '../mecanicas/pedir.ts'
import { supabase } from '../supabase.ts'
import type { Entrada, SinPublicar } from './tipos.ts'
/** De la última a la primera. Al GM le llegan también los borradores */
export const useCronica = () =>
  usePide(['cronica'], () =>
    tabla('cronica')
      .order('publicada', { ascending: false, nullsFirst: true })
      .order('id', { ascending: false })
      .returns<Entrada[]>(),
  )
export const useSinPublicar = () =>
  usePide(['sin-publicar'], () =>
    supabase
      .from('cambios')
      .select('id, tipo, nombre, seccion, cuando, quien:perfiles(nombre)')
      .order('id')
      .returns<SinPublicar[]>(),
  )
export const publicadas = (entradas: Entrada[] = []) =>
  entradas.filter((e) => e.publicada && !e.oculta)
