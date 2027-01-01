import useSWR, { useSWRConfig } from 'swr'
import { useAvisar } from '../avisos.ts'
import type { Ajustes, Hoja } from '../hoja/tipos.ts'
import { useQuien } from '../quien.ts'
import { supabase } from '../supabase.ts'
import type { Modificador } from './tipos.ts'
export function useModificadores(personaje: number) {
  return useSWR(['modificadores', personaje], async () => {
    const { data, error } = await supabase
      .from('modificadores')
      .select('*')
      .eq('personaje_id', personaje)
      .order('orden')
      .order('id')
      .returns<Modificador[]>()
    if (error) throw error
    return data
  })
}
/** Descuenta las rondas que quedan y suma las que llevan encendidos. Hace lo mismo que la base de datos */
export function trasLaRonda(mods: Modificador[], pasan: number): Modificador[] {
  return mods.map((antes) => {
    // Aim: una ronda más cargando
    const sube = antes.valor > 0 && antes.efectos.some((e) => e.cuando === 'ronda')
    const valor = Math.max(1, Math.min(99, antes.valor + pasan))
    const m = sube ? { ...antes, valor } : antes
    if (!m.encendido || !m.rondas) return m
    const quedan = Math.min(m.rondas, (m.quedan ?? m.rondas) - pasan)
    return quedan > 0 ? { ...m, quedan } : { ...m, encendido: false, quedan: m.rondas }
  })
}
type Respuesta = PromiseLike<{ error: unknown }>
export function useCambios(hoja: Hoja, mods: Modificador[]) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const puede = useQuien().puedeEditar(hoja.dueno)
  const deMods = ['modificadores', hoja.id]
  const deHoja = ['hoja', hoja.slug]
  const pon = (nuevos: Modificador[]) => mutate(deMods, nuevos, { revalidate: false })
  const ponHoja = (cambios: Partial<Ajustes>) => {
    const ajustes = { ...hoja.ajustes, ...cambios }
    mutate(deHoja, { ...hoja, ajustes }, { revalidate: false })
    return ajustes
  }
  /** La pantalla ya ha cambiado. Si guardar falla, se vuelve a lo que hay de verdad */
  async function guarda(orden: () => Respuesta) {
    if (!puede) return true
    const { error } = await orden()
    if (!error) return true
    mutate(deMods)
    mutate(deHoja)
    avisar({ tipo: 'mal', texto: 'No se ha guardado el cambio. Vuelve a intentarlo' })
    return false
  }
  return {
    /** Cambia lo que se ve, sin guardarlo todavía */
    prueba: ponHoja,
    cambia(m: Modificador, cambios: Partial<Modificador>) {
      const todos = { ...cambios }
      if (cambios.encendido && m.rondas) todos.quedan = m.rondas
      pon(mods.map((x) => (x.id === m.id ? { ...x, ...todos } : x)))
      return guarda(() => supabase.from('modificadores').update(todos).eq('id', m.id))
    },
    /** gana: la Vida y el SP que se recuperan solos con las rondas */
    async pasaRonda(
      nueva: number,
      gana?: { recursos: Hoja['recursos']; texto: string } | null,
    ) {
      const ajustes = { ...hoja.ajustes, ronda: nueva }
      const salva = (recursos: Hoja['recursos']) =>
        guarda(() => supabase.from('personajes').update({ recursos }).eq('id', hoja.id))
      pon(trasLaRonda(mods, nueva - (hoja.ajustes.ronda ?? 1)))
      const recursos = gana?.recursos ?? hoja.recursos
      mutate(deHoja, { ...hoja, ajustes, recursos }, { revalidate: false })
      const bien = await guarda(() =>
        supabase.rpc('pasar_ronda', { hoja: hoja.id, nueva }),
      )
      if (!bien || !gana || !(await salva(recursos))) return
      avisar({
        tipo: 'bien',
        clave: 'gasto',
        texto: `Ronda ${nueva}. ${gana.texto}`,
        accion: 'Deshacer',
        alPulsar: () => {
          mutate(deHoja, (h?: Hoja) => h && { ...h, recursos: hoja.recursos }, {
            revalidate: false,
          })
          salva(hoja.recursos)
        },
      })
    },
    ajusta(cambios: Partial<Ajustes>) {
      const ajustes = ponHoja(cambios)
      return guarda(() =>
        supabase.from('personajes').update({ ajustes }).eq('id', hoja.id),
      )
    },
    async guardaDefensa(cambios: Partial<Ajustes>, recursos: Hoja['recursos']) {
      const ajustes = { ...hoja.ajustes, ...cambios }
      mutate(deHoja, { ...hoja, ajustes, recursos }, { revalidate: false })
      const bien = await guarda(() =>
        supabase.from('personajes').update({ ajustes, recursos }).eq('id', hoja.id),
      )
      if (bien) avisar({ tipo: 'bien', texto: 'Defensa guardada' })
      return bien
    },
    /** Vida, SP y escudos. Siempre se puede deshacer */
    async gasta(recursos: Hoja['recursos'], texto: string) {
      const pone = (r: Hoja['recursos']) => {
        mutate(deHoja, { ...hoja, recursos: r }, { revalidate: false })
        return guarda(() =>
          supabase.from('personajes').update({ recursos: r }).eq('id', hoja.id),
        )
      }
      avisar({
        tipo: 'bien',
        clave: 'gasto',
        texto,
        accion: 'Deshacer',
        alPulsar: () => pone(hoja.recursos),
      })
      await pone(recursos)
    },
    async crea(nuevo: Partial<Modificador>, cual?: number) {
      const tabla = supabase.from('modificadores')
      const fila = { ...nuevo, personaje_id: hoja.id }
      const { error } = await (cual
        ? tabla.update(nuevo).eq('id', cual)
        : tabla.insert(fila))
      await mutate(deMods)
      avisar(
        error
          ? { tipo: 'mal', texto: 'No se ha guardado el modificador' }
          : { tipo: 'bien', texto: `${nuevo.nombre} guardado` },
      )
      return !error
    },
    async borra(m: Modificador) {
      const { error } = await supabase.from('modificadores').delete().eq('id', m.id)
      await mutate(deMods)
      avisar(
        error
          ? { tipo: 'mal', texto: `No se ha borrado ${m.nombre}` }
          : { tipo: 'bien', texto: `${m.nombre} borrado` },
      )
      return !error
    },
  }
}
