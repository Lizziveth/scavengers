import { useMemo } from 'react'
import { useSearchParams } from 'react-router'
import { camino } from '../hoja/familias.ts'
import { agrupar, type Habilidad } from '../hoja/habilidades.ts'
import { useHabilidades, useOrigenes, useSusHabilidades } from '../hoja/pedir.ts'
import type { Hoja, Origen } from '../hoja/tipos.ts'
import { useQuien } from '../quien.ts'
import { crece, enCombate } from './combate.ts'
import { useTramosDeDado } from './dadosPorNivel.ts'
import { contar, type Cuenta } from './cuenta.ts'
import { etiquetasDe, type EnSuSitio } from './etiquetas.ts'
import { alPasar, segunEvolucion } from './rondas.ts'
import { useCambios, useModificadores } from './pedir.ts'
import type { Modificador } from './tipos.ts'
export type Fila = EnSuSitio & {
  /** Elementalista, tierra y obsidiana */
  lugar: string
}
const NINGUNO: Modificador[] = []
const VACIO: never[] = []
function repartir(hoja: Hoja, origenes: Origen[], lista: Habilidad[]): Fila[] {
  const orden = hoja.ajustes.gruposDeCalculadora ?? []
  const nombresDe = (id: number | null) => {
    const o = origenes.find((x) => x.id === id)
    return o ? [o.nombre, o.nombre_en ?? o.nombre] : []
  }
  const fila = (h: Habilidad, grupo: string, origen: string, lugar: string): Fila => ({
    habilidad: h,
    etiquetas: etiquetasDe(h, hoja),
    clases: nombresDe(h.origen_id),
    grupo,
    origen,
    lugar,
  })
  const conSitio = agrupar(hoja, origenes, lista).flatMap((f) => {
    const { slug } = f.origen
    const [primera] = camino(f.origen, origenes)
    const enGrupo = f.grupos.flatMap((g) => {
      const esClase = origenes.some((o) => [o.nombre, o.nombre_en].includes(g.nombre))
      const lugar = esClase ? g.nombre : `${primera.nombre}, ${g.nombre.toLowerCase()}`
      return g.lista.map((h) => fila(h, g.nombre, slug, lugar))
    })
    const ya = new Set(enGrupo.map((x) => x.habilidad.id))
    const sueltas = f.lista.filter((h) => !ya.has(h.id))
    return [...enGrupo, ...sueltas.map((h) => fila(h, f.rotulo, slug, f.rotulo))]
  })
  const ya = new Set(conSitio.map((x) => x.habilidad.id))
  const propias = lista
    .filter((h) => !ya.has(h.id))
    .map((h) => fila(h, h.grupo ?? 'Personalizadas', '', 'Personalizada'))
  const sitio = (x: Fila) => (orden.indexOf(x.grupo) + 1 || 99) - 1
  return [...conSitio, ...propias].sort((a, b) => sitio(a) - sitio(b))
}
export function useCalculadora(hoja: Hoja) {
  const { data: crudos = NINGUNO, error: errorMods } = useModificadores(hoja.id)
  const { data: guardadas } = useHabilidades(hoja.id)
  const { data: todas, error: errorHabilidades } = useSusHabilidades(hoja)
  const { data: origenes = VACIO } = useOrigenes()
  const [notas, setNotas] = useSearchParams()
  const puede = useQuien().puedeEditar(hoja.dueno)
  const cambios = useCambios(hoja, crudos)
  const ronda = hoja.ajustes.ronda ?? 1
  const mods = useMemo(
    () =>
      crudos.flatMap((m) => {
        if (!m.habilidad_id) return m
        const esta = (h: Habilidad) => h.fila.habilidad_id === m.habilidad_id
        const suya = todas?.find(esta)
        // La de un elemento que no tiene no cuenta, aunque esté guardada
        if (todas && !suya && guardadas?.some(esta)) return []
        const conSuNivel = segunEvolucion(m, hoja, origenes, suya?.origen_id)
        // Lo que crece con las rondas o las cargas lleva contador
        return m.efectos.some(crece)
          ? { ...conSuNivel, control: 'contador' as const }
          : conSuNivel
      }),
    [crudos, hoja, origenes, todas, guardadas],
  )
  const filas = useMemo(() => {
    const suyas = (todas ?? []).filter((h) => h.donde !== 'hoja' && h.formula)
    return repartir(hoja, origenes, suyas)
  }, [hoja, origenes, todas])
  const { data: tramos } = useTramosDeDado()
  const combate = useMemo(
    () => enCombate(hoja, mods, ronda),
    // Si el GM cambia los dados por nivel, se vuelve a contar
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [hoja, mods, ronda, tramos],
  )
  /** El ×2 o el ½ por elemento es de la habilidad en la que se marcó */
  const porElemento = (x: Fila) => {
    const { ventaja } = hoja.ajustes
    return ventaja?.de === x.habilidad.nombre ? ventaja.por : 1
  }
  const datosDe = (x: Fila) => hoja.ajustes.tiradas?.[x.habilidad.nombre]
  const elegida =
    filas.find((x) => x.habilidad.id === Number(notas.get('hab'))) ??
    filas.find((x) => x.habilidad.nombre === hoja.ajustes.habilidadElegida) ??
    filas[0]
  return {
    hoja,
    mods,
    puede,
    ronda,
    filas,
    combate,
    elegida: elegida as Fila | undefined,
    cargando: !todas && !errorHabilidades,
    error: errorHabilidades ?? errorMods,
    ...cambios,
    pasaRonda: (nueva: number) =>
      cambios.pasaRonda(nueva, alPasar(hoja, mods, ronda, nueva)),
    /** La cuenta de una habilidad, con sus últimos dados */
    cuenta: (x: Fila, enOtra = combate) =>
      contar(x, enOtra, datosDe(x), porElemento(x)),
    porElemento,
    elige(x: Fila) {
      setNotas(
        (antes) => {
          antes.set('hab', String(x.habilidad.id))
          return antes
        },
        { replace: true, preventScrollReset: true },
      )
      if (puede) cambios.ajusta({ habilidadElegida: x.habilidad.nombre })
    },
    /** Mientras se escribe solo cambia la pantalla. Al salir del campo se guarda */
    apunta(x: Fila, datos: Record<string, number>, guarda = true) {
      const tiradas = { ...hoja.ajustes.tiradas, [x.habilidad.nombre]: datos }
      if (guarda) cambios.ajusta({ tiradas })
      else cambios.prueba({ tiradas })
    },
  }
}
export type Calculadora = ReturnType<typeof useCalculadora>
export const sinError = (c: Cuenta | { error: string }): c is Cuenta => !('error' in c)
