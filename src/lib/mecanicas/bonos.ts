import { SIGLAS, type Bonos } from '../hoja/tipos.ts'
const ORDEN: string[] = ['HP', 'SP', ...SIGLAS]
const sitio = (sigla: string) => {
  const i = ORDEN.indexOf(sigla)
  return i < 0 ? ORDEN.length : i
}
/** Lo que suma algo, en el orden de la hoja. La base de datos no guarda el orden */
export function listaDeBonos(bonos: Bonos | undefined) {
  return Object.entries(bonos ?? {})
    .filter((b): b is [string, number | string] => typeof b[1] !== 'boolean')
    .sort(([a], [b]) => sitio(a) - sitio(b))
}
