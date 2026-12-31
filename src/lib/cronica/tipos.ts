export type TipoDeCambio = '+' | '~' | '-'
export const CAMBIOS: Record<TipoDeCambio, [nombre: string, color: string]> = {
  '+': ['Añadido', 'cura'],
  '~': ['Modificado', 'buff'],
  '-': ['Eliminado', 'dano'],
}
export type Cambio = { tipo: TipoDeCambio; texto: string; seccion: string }
export type Entrada = {
  id: number
  version: string
  titulo: string
  categoria: string | null
  fecha: string | null
  cambios: Cambio[]
  /** Vacía si es un borrador */
  publicada: string | null
  oculta: boolean
  cambiada: string
}
