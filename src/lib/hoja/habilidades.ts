import type { TipoDeHabilidad } from '../tipos.ts'
import { camino, porFamilia } from './familias.ts'
import type { Hoja, Origen } from './tipos.ts'
export type DatoSuelto = [nombre: string, valor: string]
type Comun = {
  nombre: string
  tipo: TipoDeHabilidad
  efecto: string
  formula: string | null
  critico: boolean
  datos: DatoSuelto[]
  etiquetas: string[]
}
/** Una fila de personaje_habilidades, con la de Mecánicas dentro */
export type FilaDeHoja = {
  id: number
  habilidad_id: number | null
  personaje_id: number
  origen_id: number | null
  grupo: string | null
  orden: number
  datos: DatoSuelto[]
  donde: 'ambas' | 'hoja' | 'calculadora'
  base:
    | (Comun & {
        id: number
        nombre_en: string | null
        /** La hoja en la que se creó, si no la hizo el GM */
        creada_en: number | null
        coste: string | null
        elemento: string | null
        formula_estado: 'lista' | 'pendiente' | 'no_lleva'
      })
    | null
} & { [K in keyof Omit<Comun, 'datos'>]: Comun[K] | null }
export type Habilidad = Comun & {
  id: number
  origen_id: number | null
  grupo: string | null
  elemento: string | null
  donde: FilaDeHoja['donde']
  /** Solo sale si la tirada es crítica */
  soloCritico: boolean
  /** De cuál de los elementos del elementalista viene: Fuego */
  delElemento?: string
  /** Le falta la fórmula */
  pendiente: boolean
  /** La creó el jugador */
  propia: boolean
  /** Viene de Mecánicas, con algo cambiado en esta hoja */
  cambiada: boolean
  fila: FilaDeHoja
}
/** Lo que se puede cambiar en una hoja. Vacío: igual que en la wiki */
const PARTES = ['nombre', 'tipo', 'efecto', 'formula', 'critico', 'etiquetas'] as const
export function unir(fila: FilaDeHoja): Habilidad {
  const { base } = fila
  const tipo = fila.tipo ?? base?.tipo ?? 'utilidad'
  const formula = fila.formula ?? base?.formula ?? null
  const pide = base ? base.formula_estado === 'pendiente' : /dano|cura/.test(tipo)
  const datos = fila.datos.length ? fila.datos : (base?.datos ?? [])
  const gasta: DatoSuelto[] = base?.coste ? [['Gasta', base.coste]] : []
  return {
    id: fila.id,
    origen_id: fila.origen_id,
    grupo: fila.grupo,
    nombre: fila.nombre ?? base?.nombre ?? '[nombre]',
    tipo,
    efecto: fila.efecto ?? base?.efecto ?? '',
    formula,
    critico: fila.critico ?? base?.critico ?? false,
    elemento: base?.elemento ?? null,
    datos: datos.some(([nombre]) => nombre === 'Gasta') ? datos : [...datos, ...gasta],
    etiquetas: fila.etiquetas ?? base?.etiquetas ?? [],
    donde: fila.donde,
    soloCritico: datos.some(([nombre]) => nombre === 'Crítico'),
    pendiente: !formula && pide,
    propia: !base || base.creada_en === fila.personaje_id,
    cambiada: !!base && (fila.datos.length > 0 || PARTES.some((p) => fila[p] !== null)),
    fila,
  }
}
export type Grupo = { nombre: string; lista: Habilidad[] }
export type Familia = {
  origen: Origen
  rotulo: string
  lista: Habilidad[]
  grupos: Grupo[]
}
/** Clases, razas y poderes de la hoja, cada uno con sus grupos */
export function agrupar(
  hoja: Pick<Hoja, 'origenes' | 'ajustes'>,
  todos: Origen[],
  lista: Habilidad[],
): Familia[] {
  const porId = new Map(todos.map((o) => [o.id, o]))
  return porFamilia(hoja, todos, lista, (h) => h.origen_id).map((f) => {
    const conCamino = camino(f.origen, todos).length > 1
    // Con elementos, las que no son de ninguno van con el nombre de la clase
    const conElementos = f.lista.some((h) => h.delElemento)
    const nombre = (h: Habilidad) => {
      const o = porId.get(h.origen_id ?? 0)
      return (
        h.grupo ??
        h.delElemento ??
        ((conCamino || conElementos) && o ? (o.nombre_en ?? o.nombre) : '')
      )
    }
    const grupos = [...new Set(f.lista.map(nombre))]
      .filter(Boolean)
      .map((g) => ({ nombre: g, lista: f.lista.filter((h) => nombre(h) === g) }))
    // Un solo grupo que se llama como la clase no se repite debajo
    const sobra = grupos.length === 1 && grupos[0].nombre === f.rotulo
    return { ...f, grupos: sobra ? [] : grupos }
  })
}
