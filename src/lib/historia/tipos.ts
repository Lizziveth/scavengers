import type { Pareja } from '../pares.ts'
export type Sesion = {
  id: number
  numero: number
  titulo: string
  /** 2026-03-12 */
  fecha: string | null
  lugar: string | null
  resumen: string | null
  contenido: string
  participan: number[]
  /** Qué cambió, y a quién */
  cambios: Pareja[]
  oculta: boolean
}
export type TipoDeMundo = 'personaje' | 'lugar' | 'faccion' | 'criatura'
/** Cómo se llama uno y cómo se llama su filtro */
export const TIPOS_DE_MUNDO: Record<TipoDeMundo, [uno: string, varios: string]> = {
  personaje: ['Personaje', 'Personajes'],
  lugar: ['Lugar', 'Lugares'],
  faccion: ['Facción', 'Facciones'],
  criatura: ['Bestiario', 'Bestiario'],
}
export type DelMundo = {
  id: number
  slug: string
  tipo: TipoDeMundo | 'hito'
  nombre: string
  subtitulo: string | null
  resumen: string | null
  /** De un hito: el año o la época. Su grupo va en subtitulo, y quiénes en resumen */
  cuando: string | null
  contenido: string
  imagen: string | null
  escena: string | null
  /** Qué parte de la escena se ve: 98% 77% 2.28 */
  encuadre: string | null
  ficha: Pareja[]
  orden: number
  oculta: boolean
}
