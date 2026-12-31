import { useSWRConfig } from 'swr'
import { useAvisar } from './avisos.ts'
import { tabla, usePide } from './mecanicas/pedir.ts'
import { supabase } from './supabase.ts'
export type Cuenta = {
  id: string
  nombre: string
  rol: 'jugador' | 'gm'
  activo: boolean
  creado: string
}
export const useCuentas = () =>
  usePide(['cuentas'], () => tabla('perfiles').order('creado').returns<Cuenta[]>())
export function useGuardaCuenta() {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  /** Cambia el permiso, el rol o las hojas que lleva alguien */
  return async function guarda(
    cuenta: Cuenta,
    cambios: Partial<Pick<Cuenta, 'nombre' | 'rol' | 'activo'>>,
    hojas?: { lleva: number[]; deja: number[] },
  ) {
    const personajes = supabase.from('personajes')
    const { data, error } = await supabase
      .from('perfiles')
      .update(cambios)
      .eq('id', cuenta.id)
      .select('id')
    let bien = !error && data.length > 0
    if (bien && hojas?.lleva.length) {
      const r = await personajes.update({ dueno: cuenta.id }).in('id', hojas.lleva)
      bien = !r.error
    }
    if (bien && hojas?.deja.length) {
      const r = await personajes.update({ dueno: null }).in('id', hojas.deja)
      bien = !r.error
    }
    await Promise.all([mutate(['cuentas']), mutate('personajes')])
    avisar(
      bien
        ? { tipo: 'bien', texto: `Guardado: ${cambios.nombre ?? cuenta.nombre}` }
        : { tipo: 'mal', texto: `No se ha guardado la cuenta de ${cuenta.nombre}` },
    )
    return bien
  }
}
