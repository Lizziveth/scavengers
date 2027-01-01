export type TipoDeCambio = '+' | '~' | '-'
export const CAMBIOS: Record<TipoDeCambio, [nombre: string, color: string]> = {
  '+': ['Añadido', 'cura'],
  '~': ['Modificado', 'buff'],
  '-': ['Eliminado', 'dano'],
}
export type Cambio = {
  tipo: TipoDeCambio
  texto: string
  seccion: string
  /** Cuántas cosas nombra, si es más de una */
  n?: number
}
export type Entrada = {
  id: number

  titulo: string
  categoria: string | null
  fecha: string | null
  cambios: Cambio[]
  /** Vacía si es un borrador */
  publicada: string | null
  oculta: boolean
  /** Se publicó sola, de madrugada */
  automatica: boolean
  cambiada: string
}
/** Algo que ha cambiado y todavía no está en la Crónica */
export type SinPublicar = {
  id: number
  tipo: TipoDeCambio
  nombre: string
  seccion: string
  cuando: string
  quien: { nombre: string } | null
}
