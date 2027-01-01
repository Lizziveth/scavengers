import type { Efecto } from '../calculadora/tipos.ts'
import type { DatoSuelto } from '../hoja/habilidades.ts'
import type { Bonos, Fit, Origen } from '../hoja/tipos.ts'
import type { TipoDeHabilidad } from '../tipos.ts'
/** Lo que se sabe de una clase o una raza. Todo puede faltar */
export type FichaDeOrigen = {
  creador?: string
  porNivel?: { HP?: number; SP?: number }
  bonos?: Bonos
  requisitos?: string[]
  /** Un párrafo por línea */
  historia?: string[]
  subrazas?: [nombre: string, texto: string][]
  datos?: [nombre: string, valor: string][]
  /** Cuántas evoluciones tiene una raza */
  evoluciones?: number
  /** El personaje que la representa, y qué se dice de él */
  personaje?: string
  nota?: string
}
export type OrigenEntero = Origen & {
  descripcion: string | null
  imagen: string | null
  expandida: boolean
  nivel: number
  orden: number
  otro_padre_id: number | null
  oculta: boolean
  ficha: FichaDeOrigen
}
export type FitDeWiki = Fit & { oculta: boolean }
export type HabilidadDeWiki = {
  id: number
  origen_id: number
  nombre: string
  nombre_en: string | null
  tipo: TipoDeHabilidad
  efecto: string
  coste: string | null
  elemento: string | null
  formula: string | null
  formula_estado: 'lista' | 'pendiente' | 'no_lleva'
  critico: boolean
  datos: DatoSuelto[]
  etiquetas: string[]
  /** Lo que hace en la calculadora al encenderla en Modificadores */
  efectos?: Efecto[]
  creada_en: number | null
  oculta: boolean
}
export type Categoria = 'buff' | 'debuff' | 'control' | 'turno' | 'terreno'
/** Cada clase de estado y la gema que lleva */
export const CATEGORIAS: Record<Categoria, [texto: string, gema: TipoDeHabilidad]> = {
  buff: ['Buff', 'buff'],
  debuff: ['Debuff', 'debuff'],
  control: ['Control', 'pasiva'],
  turno: ['Daño por turno', 'dano'],
  terreno: ['Terreno', 'utilidad'],
}
export type Nivel = { nombre?: string; texto?: string; valor?: string; pide?: string[] }
export type Pagina = {
  id: number
  slug: string
  tipo: 'regla' | 'estado' | 'termino' | 'portada' | 'elemento' | 'fusion'
  nombre: string
  nombre_en: string | null
  resumen: string | null
  contenido: string
  categoria: Categoria | null
  orden: number
  niveles: Nivel[]
  oculta: boolean
}
export type ObjetoDeWiki = {
  id: number
  slug: string
  nombre: string
  subtitulo: string | null
  puesto: string | null
  conjunto: string | null
  ranuras: number
  efecto: string | null
  historia: string | null
  imagen: string | null
  sobresale: boolean
  orden: number
  bonos: Bonos
  creada_en: number | null
  oculta: boolean
}
/** Una línea de la vista indice: lo que enseñan el buscador y las vistas previas */
export type Entrada = {
  sitio: number
  tipo:
    | 'estado'
    | 'termino'
    | 'regla'
    | 'elemento'
    | 'clase'
    | 'raza'
    | 'fit'
    | 'objeto'
    | 'habilidad'
    | 'mundo'
    | 'personaje'
    | 'sesion'
  nombre: string
  nombre_en: string | null
  resumen: string | null
  color: string | null
  detalle: string | null
  ruta: string
  datos: FichaDeOrigen & Bonos & { peso?: number; formula?: string }
}
