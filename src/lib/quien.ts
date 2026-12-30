import { createContext, useContext } from 'react'
import type { useSesion } from './sesion.ts'
export type Sesion = ReturnType<typeof useSesion>
export const ContextoDeSesion = createContext<Sesion>({
  estado: 'cargando',
  perfil: null,
})
/**quien está usando la web y qu puede hacer */
export function useQuien() {
  const { estado, perfil } = useContext(ContextoDeSesion)
  return {
    estado,
    perfil,
    esGM: perfil?.rol === 'gm' && perfil.activo,
    /**puede editar una hoja de este dueño? */
    puedeEditar: (dueno: string | null) =>
      !!perfil?.activo && (perfil.rol === 'gm' || perfil.id === dueno),
  }
}
