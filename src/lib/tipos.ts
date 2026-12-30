export const TEMAS = ['morado', 'verde', 'rojo', 'azul', 'ambar', 'negro'] as const
export type Tema = (typeof TEMAS)[number]
/**los 6 tags de habilidad*/
export const TIPOS = {
  dano: 'Daño',
  cura: 'Cura',
  buff: 'Buff',
  debuff: 'Debuff',
  utilidad: 'Utilidad',
  pasiva: 'Pasiva',
} as const
export type TipoDeHabilidad = keyof typeof TIPOS
/** ayuda para identificar que tipos sean*/
export type Perfil = {
  id: string
  nombre: string
  rol: 'jugador' | 'gm'
  activo: boolean
  tema: Tema
}
