import { tabla, usePaginas, usePide } from '../mecanicas/pedir.ts'
import type { DelMundo, Sesion } from './tipos.ts'
/** De la última a la primera */
export const useSesiones = () =>
  usePide(['sesiones'], () =>
    tabla('sesiones').order('numero', { ascending: false }).returns<Sesion[]>(),
  )
export const useMundo = () =>
  usePide(['mundo'], () =>
    tabla('mundo').order('orden').order('id').returns<DelMundo[]>(),
  )
/** Los textos y dibujos de cada portada: portada-historia, portada-sesiones… */
export function usePortada(slug: string) {
  const { data } = usePaginas('portada')
  const portada = data?.find((p) => p.slug === slug)
  return {
    titulo: portada?.nombre ?? '',
    texto: portada?.contenido ?? '',
    dibujos: (portada?.niveles ?? []) as unknown as string[],
  }
}
