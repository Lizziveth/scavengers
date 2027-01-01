import type { Dano } from '../lib/elementos.ts'
type Dicho = { signo: string; corto: string; ataca: string; recibe: string }
/** Cómo se lee cada casilla de la tabla */
export const DICE: Record<Dano, Dicho> = {
  '2': {
    signo: '×2',
    corto: 'el doble',
    ataca: 'Hace el doble de daño a',
    recibe: 'Recibe el doble de daño de',
  },
  '½': {
    signo: '½',
    corto: 'la mitad',
    ataca: 'Hace la mitad de daño a',
    recibe: 'Recibe la mitad de daño de',
  },
  '-': {
    signo: '—',
    corto: 'sin efecto',
    ataca: 'No le hace daño a',
    recibe: 'No le hace daño',
  },
  '·': { signo: '×1', corto: 'normal', ataca: '', recibe: '' },
}
