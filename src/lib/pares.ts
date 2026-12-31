export type Pareja = [nombre: string, valor: string]
/** «Raza: Elfo» en cada línea → [['Raza', 'Elfo']] */
export function aParejas(texto: string): Pareja[] {
  return texto
    .split('\n')
    .map((linea) => linea.trim())
    .filter(Boolean)
    .map((linea) => {
      const corte = linea.indexOf(':')
      if (corte < 0) return [linea, '']
      return [linea.slice(0, corte).trim(), linea.slice(corte + 1).trim()]
    })
}
export const deParejas = (parejas: Pareja[] = []) =>
  parejas.map(([nombre, valor]) => `${nombre}: ${valor}`).join('\n')
/** Una cosa por línea → ['Sortilegio', 'Artilugio mágico'] */
export const aLineas = (texto: string) =>
  texto
    .split('\n')
    .map((linea) => linea.trim())
    .filter(Boolean)
