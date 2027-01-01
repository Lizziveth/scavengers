import type { Sigla } from '../hoja/tipos.ts'
/** Los del mismo paso se suman. Los pasos se multiplican entre sí */
export const PASOS = {
  terceros: 'Terceros',
  clase: 'Clase y raza',
  fits: 'Fits',
  final: 'Cartas y finales',
} as const
export type Paso = keyof typeof PASOS
export type Que =
  | Sigla
  // Las ocho a la vez
  | 'TODAS'
  | 'ASPD'
  | 'MOV'
  | 'HPMAX'
  | 'SPMAX'
  | 'DEF'
  | 'MDEF'
  // Multiplica en su paso, suma después de Clase y raza, o suma a la base
  | 'dano'
  | 'suma'
  | 'base'
  // Daño que se hace aparte y no pasa por la cuenta
  | 'aparte'
  | 'critico'
  | 'dano_critico'
  | 'tirada'
  | 'retirada'
  // Lo que se recupera solo al pasar de ronda
  | 'vida_ronda'
  | 'sp_ronda'
  // Los usa Defensa
  | 'reduccion'
  | 'escudo'
  | 'sin_defensa'
  // Por debajo de esto, el golpe no hace nada
  | 'umbral'

/** Vacío: a todas. Basta con que la habilidad esté en uno de los elegidos */
export type Ambito = {
  etiquetas?: string[]
  /** Un texto suelto es de antes, cuando solo se podía elegir uno */
  grupo?: string | string[]
  origen?: string | string[]
  habilidad?: string | string[]
}
export type ClaseDeAmbito = keyof Ambito
export type Efecto = {
  que: Que
  /** Un número o una fórmula: "(INT + STR) / 2" */
  cantidad: number | string
  unidad?: '%'
  paso?: Paso
  ambito?: Ambito
  /** impar, par, el nombre de una opción, o base y evolucion: antes y después de la
   * primera evolución de la clase. ronda y carga: cuenta una vez por cada una */
  cuando?: string
  nombre?: string
  /** De qué protege: fisica, magica… */
  de?: string
}
/** Una fila de la tabla modificadores */
export type Modificador = {
  id: number
  nombre: string
  detalle: string | null
  origen: string
  propio: boolean
  control: 'interruptor' | 'contador' | 'opciones' | 'automatica'
  encendido: boolean
  valor: number
  opciones: string[]
  rondas: number | null
  quedan: number | null
  fijado: boolean
  orden: number
  objeto_id: number | null
  /** La habilidad de Mecánicas de la que sale */
  habilidad_id?: number | null
  efectos: Efecto[]
}
/** Los tres que se gastan antes que la Vida, en este orden */
export const ESCUDOS = {
  armadura: 'Armadura',
  clase: 'Armor class',
  falsa: 'Vida falsa',
} as const
export type Escudo = keyof typeof ESCUDOS

/** De qué puede proteger algo. Son las filas de Reducciones, en Defensa */
export const DANOS: Record<string, string> = {
  general: 'Todo',
  fisica: 'Físico',
  magica: 'Mágico',
  espiritual: 'Espiritual',
  distancia: 'A distancia',
  cuerpo: 'Cuerpo a cuerpo',
  desgarrante: 'Desgarrante',
  perforante: 'Perforante',
  contundente: 'Contundente',
  elemental: 'De todos los elementos',
  fuego: 'De fuego',
  agua: 'De agua',
  viento: 'De viento',
  tierra: 'De tierra',
  rayo: 'De electricidad',
  planta: 'De planta',
  luz: 'De luz',
  oscuridad: 'De oscuridad',
  sombra: 'De sombra',
  tiempo: 'De tiempo',
  gravedad: 'De gravedad',
  veneno: 'De veneno',
  estelar: 'Estelar',
  demoniaca: 'Demoníaco',
  maldito: 'Maldito',
  sagrada: 'Sagrado',
}

/** Cómo se lee cada etiqueta al crear un modificador */
export const ETIQUETAS: Record<string, string> = {
  elemental: 'Elementales',
  magica: 'Mágicas',
  natura: 'Magia natural',
  natural: 'Elementos naturales',
  afin: 'De un elemento afín',
  no_afin: 'De un elemento no afín',
  otro_elemento: 'De otro elemento que no sea el más alto',
  fuego_tierra: 'Fuego, luz y tierra',
  fuego: 'Fuego',
  agua: 'Agua',
  viento: 'Viento',
  tierra: 'Tierra',
  rayo: 'Electricidad',
  planta: 'Planta',
  luz: 'Luz',
  oscuridad: 'Oscuridad',
  tiempo: 'Tiempo',
  gravedad: 'Gravedad',
  distancia: 'A distancia',
  arma: 'Con el arma',
  espada: 'Con espada',
  katana: 'Con katana',
  guadana: 'Con guadaña u hoz',
  arco: 'Con arco',
  mascota: 'De la mascota',
  trampa: 'Trampas',
}
