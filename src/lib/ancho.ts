import { useSyncExternalStore } from 'react'
import { useQuien } from './quien.ts'
/** Avisa cuando la ventana cruza un ancho */
function crear(consulta: string) {
  const mira = window.matchMedia(consulta)
  const vigila = (cambio: () => void) => {
    mira.addEventListener('change', cambio)
    return () => mira.removeEventListener('change', cambio)
  }
  return () => useSyncExternalStore(vigila, () => mira.matches)
}
export const useMovil = crear('(width < 768px)')
/** Tableta o móvil: las columnas ya van una debajo de otra */
export const useEstrecha = crear('(width < 1024px)')
/** En el móvil se mira la hoja y se usa la calculadora, pero no se edita */
export function useEdicion(dueno: string | null) {
  const { puedeEditar } = useQuien()
  const movil = useMovil()
  return puedeEditar(dueno) && !movil
}
