import { useSWRConfig } from 'swr'
import { useAvisar } from '../avisos.ts'
import { supabase } from '../supabase.ts'
import type { Fit, Hoja, Origen } from './tipos.ts'
type Suyo = Hoja['origenes'][number]
type Respuesta = PromiseLike<{ error: unknown }>
export function useAcciones(hoja: Hoja) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const id = { personaje_id: hoja.id }
  /** Hace el cambio, vuelve a pedir la hoja y dice cómo ha ido */
  async function haz(orden: Respuesta, bien: string) {
    const { error } = await orden
    await mutate(['hoja', hoja.slug])
    mutate('personajes')
    avisar(
      error
        ? { tipo: 'mal', texto: 'No se ha guardado el cambio. Vuelve a intentarlo' }
        : { tipo: 'bien', texto: bien },
    )
    return !error
  }
  return {
    haz,
    anadeOrigen: (o: Origen) =>
      haz(
        supabase.rpc('anadir_origen', { hoja: hoja.id, nuevo: o.id }),
        `${o.nombre} añadido a la hoja`,
      ),
    cambiaOrigen: (s: Suyo, cambios: { nivel: number; experiencia: number }) =>
      haz(
        supabase
          .from('personaje_origenes')
          .update(cambios)
          .match({ ...id, origen_id: s.origen.id }),
        `${s.origen.nombre} guardado`,
      ),
    quitaOrigen: (o: Origen) =>
      haz(
        supabase.rpc('quitar_origen', { hoja: hoja.id, viejo: o.id }),
        `${o.nombre} quitado de la hoja`,
      ),
    anadeFit: (f: Fit, requisito: string | null) =>
      haz(
        supabase.from('personaje_fits').insert({ ...id, fit_id: f.id, requisito }),
        `${f.nombre} añadido a la hoja`,
      ),
    cambiaFit: (f: Fit, cambios: { requisito: string | null; efecto: string | null }) =>
      haz(
        supabase
          .from('personaje_fits')
          .update(cambios)
          .match({ ...id, fit_id: f.id }),
        `${f.nombre} guardado`,
      ),
    quitaFit: (f: Fit) =>
      haz(
        supabase
          .from('personaje_fits')
          .delete()
          .match({ ...id, fit_id: f.id }),
        `${f.nombre} quitado de la hoja`,
      ),
  }
}
