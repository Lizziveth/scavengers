import { sinTildes } from '../formulas/piezas.ts'
export const ABECEDARIO = [...'ABCDEFGHIJKLMNOPQRSTUVWXYZ']
/** Junta los nombres por su primera letra. Lo que no empieza por letra va en # */
export function porLetra<T extends { nombre: string }>(cosas: T[]): [string, T[]][] {
  const grupos = new Map<string, T[]>()
  for (const cosa of cosas) {
    const letra = sinTildes(cosa.nombre).charAt(0).toUpperCase()
    const cual = ABECEDARIO.includes(letra) ? letra : '#'
    grupos.set(cual, [...(grupos.get(cual) ?? []), cosa])
  }
  return [...grupos].sort(([a], [b]) => a.localeCompare(b))
}
/** Parte una lista en dos. Si es impar, la primera se queda con una más */
export function enDos<T>(lista: T[]): [T[], T[]] {
  const mitad = Math.ceil(lista.length / 2)
  return [lista.slice(0, mitad), lista.slice(mitad)]
}
