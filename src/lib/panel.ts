import { tabla, usePide } from './mecanicas/pedir.ts'
import type { TablaDeWiki } from './wiki.ts'
export type EnPanel = {
  tabla: TablaDeWiki
  id: number
  nombre: string
  categoria: string
  oculta: boolean
  cambiada: string
  /** Dónde se ve en la web */
  ruta: string
}
/** Todo lo que se puede editar, con lo último que se tocó primero */
export const usePanel = () =>
  usePide(['panel'], () =>
    tabla('panel')
      .order('cambiada', { ascending: false })
      .order('nombre')
      .limit(10000)
      .returns<EnPanel[]>(),
  )
/** Lo que se puede crear: su nombre en la dirección, el que se lee y su categoría */
export const NUEVAS = [
  ['clase', 'Clase', 'Clases'],
  ['raza', 'Raza', 'Razas'],
  ['habilidad', 'Habilidad', 'Habilidades'],
  ['fit', 'Fit', 'Fits'],
  ['objeto', 'Objeto', 'Objetos'],
  ['conjunto', 'Set', 'Sets'],
  ['estado', 'Estado alterado', 'Estados alterados'],
  ['regla', 'Regla', 'Reglas'],
  ['termino', 'Término del glosario', 'Glosario'],
  ['poder', 'Otro poder', 'Otros poderes'],
] as const
