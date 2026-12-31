import { SIGLAS, type Bonos } from '../hoja/tipos.ts'
import { conSigno, leerNumero } from '../numeros.ts'
import { aParejas } from '../pares.ts'
const ORDEN: string[] = ['HP', 'SP', ...SIGLAS]
const sitio = (sigla: string) => {
  const i = ORDEN.indexOf(sigla)
  return i < 0 ? ORDEN.length : i
}
/** «STR: +50» en cada línea → { STR: 50 }. Lo que no es un número se queda igual */
export function aBonos(texto: string): Bonos {
  const bonos = aParejas(texto).filter(([, valor]) => valor)
  return Object.fromEntries(
    bonos.map(([sigla, valor]) => [
      sigla.toUpperCase(),
      leerNumero(valor.replace(/^\+/, '')) ?? valor,
    ]),
  )
}
export const deBonos = (bonos: Bonos | undefined) =>
  listaDeBonos(bonos)
    .map(([sigla, n]) => `${sigla}: ${typeof n === 'number' ? conSigno(n) : n}`)
    .join('\n')

/** Lo que suma algo, en el orden de la hoja. La base de datos no guarda el orden */
export function listaDeBonos(bonos: Bonos | undefined) {
  return Object.entries(bonos ?? {})
    .filter((b): b is [string, number | string] => typeof b[1] !== 'boolean')
    .sort(([a], [b]) => sitio(a) - sitio(b))
}
