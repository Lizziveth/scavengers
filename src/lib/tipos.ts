export const TEMAS = ['morado', 'verde', 'rojo', 'azul', 'ambar', 'negro'] as const
export type Tema = (typeof TEMAS)[number]
/** ayuda para identificar que tipos se*/
export type Perfil = {
  id: string
  nombre: string
  rol: 'jugador' | 'gm'
  activo: boolean
  tema: Tema
}
