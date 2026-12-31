import { datosQuePide } from './calcular.ts'
import { leer } from './leer.ts'
import type { Nodo } from './piezas.ts'
export type Prueba =
{ bien: true; arbol: Nodo; pide: string[] } | { bien: false; error: string }
/** Lee una fórmula sin romper la página si está mal escrita */
export function probar(formula: string): Prueba {
try {
const arbol = leer(formula)
return { bien: true, arbol, pide: datosQuePide(arbol) }
} catch (error) {
return {
bien: false,
error: error instanceof Error ? error.message : 'No se entiende',
}
}
}
/** 1D10 se tira o se escribe; enemigos solo se escribe */
export const esDado = (dato: string) => /^\d+D\d+$/.test(dato)
export const comoSePide = (dato: string) =>
esDado(dato) ? 'Se tira o se escribe' : 'Se escribe'
/** enemigos → Enemigos, y los dados se quedan igual */
export const conMayuscula = (dato: string) => dato[0].toUpperCase() + dato.slice(1)
