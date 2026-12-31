import type { Valores } from '../formulas/piezas.ts'
import { maximo, secundarias, total } from './stats.ts'
import { SIGLAS, type Hoja } from './tipos.ts'
const SIN_ATAQUE = SIGLAS.filter((s) => s !== 'ATK' && s !== 'MATK')
/** Todo lo que una fórmula puede leer de la hoja */
export function valoresDe(hoja: Hoja): Valores {
  const { DEF, MDEF, ASPD, Movimiento } = secundarias(hoja)
  const altas = SIN_ATAQUE.map((s) => total(hoja, s)).sort((a, b) => b - a)
  return {
    ...Object.fromEntries(SIGLAS.map((s) => [s, total(hoja, s)])),
    MAYOR: altas[0],
    SEGUNDA: altas[1],
    HP: hoja.recursos.vida?.ahora ?? 0,
    HPMAX: maximo(hoja, 'vida'),
    SP: hoja.recursos.sp?.ahora ?? 0,
    SPMAX: maximo(hoja, 'sp'),
    NIVEL: hoja.nivel,
    ASPD,
    MOV: Movimiento,
    DEF,
    MDEF,
  }
}
