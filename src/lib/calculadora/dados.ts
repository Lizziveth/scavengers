import { calcular } from '../formulas/calcular.ts'
import { esDado, probar } from '../formulas/probar.ts'
import { sinTildes } from '../formulas/piezas.ts'
import type { DatoSuelto } from '../hoja/habilidades.ts'
export type Azar = (caras: number) => number
const azar: Azar = (caras) => {
  const [n] = crypto.getRandomValues(new Uint32Array(1))
  return (n % caras) + 1
}
/** "3 + 1D3" → de 4 a 6. Si no es una tirada, null */
export function tirar(texto: string, tira = azar): number | null {
  const prueba = probar(texto)
  if (!prueba.bien || !prueba.pide.length || !prueba.pide.every(esDado)) return null
  const caras = Object.fromEntries(
    prueba.pide.map((dado) => {
      const [cuantos, lados] = dado.split('D').map(Number)
      const suma = Array.from({ length: cuantos }, () => tira(lados))
      return [dado, suma.reduce((a, b) => a + b, 0)]
    }),
  )
  try {
    return calcular(prueba.arbol, caras)
  } catch {
    // STR + 1D6 no se puede tirar: falta saber cuánto es STR
    return null
  }
}
/** Cómo se tira un dato: 1D10 se tira solo; las dagas, con lo que diga la habilidad */
export function tiradaDe(dato: string, sueltos: DatoSuelto[]) {
  if (esDado(dato)) return dato
  const suelto = sueltos.find(([nombre]) => sinTildes(nombre) === dato)
  return suelto && tirar(suelto[1], () => 1) !== null ? suelto[1] : null
}
/** Entre qué números puede salir un dado: 2D6, de 2 a 12 */
export function limites(dado: string) {
  const [cuantos, lados] = dado.split('D').map(Number)
  return [cuantos, cuantos * lados] as const
}
