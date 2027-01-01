import { useSWRConfig } from 'swr'
import { useAvisar } from '../avisos.ts'
import { useQuien } from '../quien.ts'
import { supabase } from '../supabase.ts'
import { alCambiar } from './equipo.ts'
import type { DeClase } from './evolucion.ts'
import type { Habilidad } from './habilidades.ts'
import type { TextoDeHoja } from './textos.ts'
import type { Fit, Hoja, Objeto, Origen, Texto } from './tipos.ts'
type Suyo = Hoja['origenes'][number]
type Respuesta = PromiseLike<{ error: unknown }>
/** Lo que se puede cambiar de un objeto */
export type DatosDeObjeto = Partial<Omit<Objeto, 'id' | 'objeto'>> & {
  objeto_id?: number | null
}
export type DatosDeTexto = Partial<Omit<Texto, 'id'>> & {
  tipo?: string
  privada?: boolean
}
/** Hace varias órdenes a la vez. Falla si falla una */
const todas = (ordenes: Respuesta[]): Respuesta =>
  Promise.all(ordenes).then((r) => ({ error: r.find((x) => x.error)?.error ?? null }))
export function useAcciones(hoja: Hoja) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const puede = useQuien().puedeEditar(hoja.dueno)
  const id = { personaje_id: hoja.id }
  /** Hace el cambio, vuelve a pedir la hoja y dice cómo ha ido */
  async function haz(orden: Respuesta, bien: string) {
    const { error } = await orden
    await Promise.all([
      mutate(['hoja', hoja.slug]),
      mutate(['habilidades', hoja.id]),
      mutate(['textos', hoja.id]),
      mutate('personajes'),
    ])
    avisar(
      error
        ? { tipo: 'mal', texto: 'No se ha guardado el cambio. Vuelve a intentarlo' }
        : { tipo: 'bien', texto: bien },
    )
    return !error
  }
  /** Cambia los números de la hoja y después la clase. Si la clase falla, los devuelve */
  async function conNumeros(nuevos: DeClase | null, clase: () => Respuesta) {
    const pon = ({ stats, recursos, ajustes }: DeClase) =>
      supabase
        .from('personajes')
        .update({ stats, recursos, ajustes })
        .eq('id', hoja.id)
        .select('id')
        .single()
    if (!nuevos) return clase()
    const puestos = await pon(nuevos)
    if (puestos.error) return puestos
    const r = await clase()
    if (r.error) await pon(hoja)
    return r
  }
  /** Equipa sin esperar a la respuesta. Si falla, haz() la deja como estaba */
  async function equipa(cual: Objeto, hueco: string | null) {
    const objetos = alCambiar(hoja.objetos, cual, hueco)
    await mutate(['hoja', hoja.slug], { ...hoja, objetos }, { revalidate: false })
    // Sin permiso, el cambio se queda en este navegador
    if (!puede) return true
    return haz(
      hueco
        ? supabase.rpc('equipar', { cual: cual.id, hueco })
        : supabase
            .from('personaje_objetos')
            .update({ equipado: false })
            .eq('id', cual.id),
      hueco ? `${cual.nombre} equipado` : `${cual.nombre} guardado en la mochila`,
    )
  }
  return {
    haz,
    equipa,
    guardaObjeto: (este: Objeto | null, datos: DatosDeObjeto) => {
      const tabla = supabase.from('personaje_objetos')
      return haz(
        este
          ? tabla.update(datos).eq('id', este.id)
          : tabla.insert({ ...datos, ...id }),
        `${datos.nombre ?? este?.nombre} guardado`,
      )
    },
    borraObjeto: (o: Objeto) =>
      haz(
        supabase.from('personaje_objetos').delete().eq('id', o.id),
        `${o.nombre} borrado`,
      ),
    guardaCartas: (cambios: Pick<Objeto, 'id' | 'cartas'>[], bien: string) =>
      haz(
        todas(
          cambios.map(({ id: cual, cartas }) =>
            supabase.from('personaje_objetos').update({ cartas }).eq('id', cual),
          ),
        ),
        bien,
      ),
    guardaHabilidad: (h: Habilidad | null, datos: object, nombre: string) => {
      const tabla = supabase.from('personaje_habilidades')
      return haz(
        h
          ? tabla.update(datos).eq('id', h.id)
          : tabla.insert({ ...datos, ...id, orden: 999 }),
        `${nombre} guardada`,
      )
    },
    quitaHabilidad: (h: Habilidad) =>
      haz(
        supabase.from('personaje_habilidades').delete().eq('id', h.id),
        `${h.nombre} quitada de la hoja`,
      ),
    guardaTexto: (cual: number | null, datos: DatosDeTexto) => {
      const tabla = supabase.from('personaje_textos')
      return haz(
        cual ? tabla.update(datos).eq('id', cual) : tabla.insert({ ...datos, ...id }),
        `${datos.titulo ?? 'Texto'} guardado`,
      )
    },
    /** Sin aviso: se usa mientras alguien escribe */
    guardaNota: async (cual: number, datos: DatosDeTexto) => {
      // Primero en este navegador: si vuelves enseguida, ya está lo nuevo
      mutate(
        ['textos', hoja.id],
        (antes?: TextoDeHoja[]) =>
          antes?.map((t) => (t.id === cual ? ({ ...t, ...datos } as TextoDeHoja) : t)),
        { revalidate: false },
      )
      const { data, error } = await supabase
        .from('personaje_textos')
        .update(datos)
        .eq('id', cual)
        .select('id')
      mutate(['textos', hoja.id])
      return !error && data.length > 0
    },
    creaNota: async (datos: DatosDeTexto) => {
      const { data, error } = await supabase
        .from('personaje_textos')
        .insert({ ...datos, ...id, tipo: 'nota', privada: false })
        .select('id')
        .single()
      await mutate(['textos', hoja.id])
      if (error) avisar({ tipo: 'mal', texto: 'No se ha podido crear la nota.' })
      return data?.id as number | undefined
    },
    borraTexto: (t: Pick<Texto, 'id' | 'titulo'>) =>
      haz(
        supabase.from('personaje_textos').delete().eq('id', t.id),
        `${t.titulo} borrado`,
      ),
    anadeOrigen: (o: Origen, numeros: DeClase | null) =>
      haz(
        conNumeros(numeros, () =>
          supabase.rpc('anadir_origen', { hoja: hoja.id, nuevo: o.id }),
        ),
        `${o.nombre} añadido a la hoja`,
      ),
    /** Solo para Anti-clase: entran las habilidades de otra, como contras */
    contrarresta: (o: Origen) =>
      haz(
        supabase.rpc('contrarresta', { hoja: hoja.id, clase: o.id }),
        `Anti ${o.nombre} añadida a la hoja`,
      ),
    cambiaOrigen: (s: Suyo, cambios: { nivel: number; experiencia: number }) =>
      haz(
        supabase
          .from('personaje_origenes')
          .update(cambios)
          .match({ ...id, origen_id: s.origen.id }),
        `${s.origen.nombre} guardado`,
      ),
    hacePrincipal: (o: Origen, { stats, recursos, ajustes }: DeClase) =>
      haz(
        supabase
          .from('personajes')
          .update({ stats, recursos, ajustes })
          .eq('id', hoja.id),
        `${o.nombre} es la clase principal`,
      ),
    quitaOrigen: (o: Origen, numeros: DeClase | null) =>
      haz(
        conNumeros(numeros, () =>
          supabase.rpc('quitar_origen', { hoja: hoja.id, viejo: o.id }),
        ),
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
