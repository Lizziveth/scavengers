import type { Efecto, Escudo } from '../calculadora/tipos.ts'
import type { TipoDeHabilidad } from '../tipos.ts'
import type { Tramos } from './constitucion.ts'
import type { Conjunto } from './conjuntos.ts'
export const NOMBRES = {
  STR: 'Fuerza',
  AGI: 'Agilidad',
  DEX: 'Destreza',
  CNS: 'Constitución',
  INT: 'Inteligencia',
  LCK: 'Suerte',
  CHR: 'Carisma',
  SAB: 'Sabiduría',
  ATK: 'Ataque',
  MATK: 'Ataque mágico',
} as const
export type Sigla = keyof typeof NOMBRES
export const SIGLAS = Object.keys(NOMBRES) as Sigla[]
/** Cada estadística, por partes. de20: puntos gastados después de los 700 */
export type Partes = {
  base: number
  nivel: number
  evo: number
  bonos: number
  de20?: number
  factor?: number
}
/** Vida o SP: ahora es lo que queda; el máximo es la suma del resto y el equipo */
export type Recurso = {
  nombre?: string
  ahora: number
  base: number
  nivel: number
  evo: number
  extra: number
}
export type Carta = { nombre: string; efecto: string; efectos?: Efecto[] }
export type Bonos = Record<string, number | string | boolean>
export type Objeto = {
  id: number
  nombre: string
  cantidad: number
  puesto: string | null
  equipado: boolean
  mejora: number
  bonos: Bonos
  cartas: (Carta | null)[]
  efecto: string | null
  imagen: string | null
  objeto: {
    slug: string
    nombre: string
    puesto: string | null
    conjunto: string | null
    efecto: string | null
    bonos: Bonos
    imagen: string | null
  } | null
}
/** Un texto de la hoja: un compañero, un capítulo, una nota… */
export type Texto<Datos = Record<string, unknown>> = {
  id: number
  titulo: string
  contenido: string
  orden: number
  datos: Datos
}
export type Companero = Texto<{ nivel?: number; etiqueta?: string; imagen?: string }>

export type Origen = {
  id: number
  slug: string
  tipo: 'clase' | 'raza' | 'poder'
  nombre: string
  nombre_en: string | null
  padre_id: number | null
  /** En el que se consigue. Las base, 0 */
  nivel: number
  /** Lo que da cada nivel y lo que da al conseguirla, si la wiki lo dice */
  porNivel?: { HP?: number; SP?: number } | null
  bonos?: Bonos | null
}
export type Fit = {
  id: number
  nombre: string
  tipo: 'estadistica' | 'clase' | 'raza' | 'natural'
  stat: Sigla | null
  /** Vacío si no se sabe */
  peso: number | null
  /** Lo que pide, o de cuál es la evolución */
  requisito: string | null
  /** La hoja en la que lo creó un jugador */
  creada_en?: number | null
  efecto: string
  origen_id: number | null
  /** Solo lo ve quien tiene ese elemento: "Fuego". Vacío, todos */
  elemento?: string | null
  /** No llega con la clase: lo pone un GM */
  a_mano?: boolean
  bonos: Efecto[]
}
/** Una reducción apuntada a mano. Con objeto, solo cuenta si lo llevas */
export type Reduccion = {
  de: string
  nombre: string
  cantidad: number
  objeto?: string
}
export type Golpe = {
  cuanto: number
  clase: 'fisica' | 'magica'
  alcance: 'cuerpo' | 'distancia'
  elementos: string[]
  forma: string
  /** Por su elemento contra el tuyo: 2 o 0,5 */
  por?: number
}
/** Carta de rayo, 5: suma un 5 % del máximo. En negativo, lo resta */
export type Atajo = [nombre: string, porciento: number]
export type Ajustes = {
  reducciones?: Reduccion[]
  inmunidades?: { cuando: string; cuales: string[] }[]
  atajos?: { vida?: Atajo[]; sp?: Atajo[] }
  golpe?: Golpe
  ataque?: 'propio' | 'sigue'
  aspd?: number
  movimiento?: number
  critico?: number
  ronda?: number
  /** Los elementos a los que es afín y el que tiene más alto */
  afines?: string[]
  elementoAlto?: string
  /** El elemento de esa habilidad le gana al del enemigo, o pierde: 2 o 0,5 */
  ventaja?: { de: string; por: number }
  gruposDeCalculadora?: string[]
  habilidadElegida?: string
  /** El último dado de cada habilidad: { "Mina": { "3D20": 14 } } */
  tiradas?: Record<string, Record<string, number>>
  /** En qué niveles se puso cada punto de CNS. De eso depende la Vida que da */
  constitucion?: Tramos
  /** La Vida de la CNS está escrita en extra, y no se calcula */
  constitucionAMano?: boolean
  /** La única clase que da la base, la Vida y el SP de cada nivel y los bonos */
  principal?: string
  /** Lo que ha sumado solo cada clase, para poder restarlo */
  evos?: Record<string, Bonos>
  notaDeStats?: string
  rotulos?: Record<string, string>
  notas?: Record<string, string>
  orden?: number
  retirado?: boolean
  dinero?: number
  pesoMax?: number
  conjuntos?: { nombre: string; piezas: string; efecto: string }[]
  grupo?: Grupo
}
/** Con quién viaja. Si alguien tiene hoja, slug dice cuál */
export type Integrante = { slug?: string; nombre: string; texto: string }
export type Grupo = {
  nombre: string
  objetivo: string
  detalle: string
  quienes: Integrante[]
}
export type Hoja = {
  id: number
  dueno: string | null
  slug: string
  nombre: string
  titulo: string | null
  apodo: string | null
  nivel: number
  es_npc: boolean
  imagen: string | null
  oculta: boolean
  identidad: Record<string, string>
  stats: Partial<Record<Sigla, Partes>>
  recursos: {
    vida?: Recurso
    sp?: Recurso
    xp?: number
    /** Lo puesto a mano y lo que se ha gastado de cada escudo */
    escudos?: Partial<Record<Escudo, { puesto?: number; gastado?: number }>>
    recibido?: number
    curado?: number
  }
  ajustes: Ajustes
  objetos: Objeto[]
  /** Todos los sets de Mecánicas */
  conjuntos: Conjunto[]
  origenes: { nivel: number; experiencia: number; origen: Origen }[]
  fits: { requisito: string | null; efecto: string | null; fit: Fit }[]
  /** También los de elementos que ahora no tiene */
  fitsGuardados?: Hoja['fits']
  /** Los elementos que tiene apuntados y un elementalista ya no puede usar */
  sinUso?: string[]
  habilidades: { origen_id: number | null }[]
  companeros: Companero[]
}
export type Tipo = TipoDeHabilidad
