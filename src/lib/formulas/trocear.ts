// Las cuatro formas que puede tener una pieza
const DADO = String.raw`\d+[dD]\d+`
const NUMERO = String.raw`\d{1,3}(?:\.\d{3})+(?:,\d+)?|\d+(?:,\d+)?`
const PALABRA = String.raw`\p{L}[\p{L}\d_]*`
const SIGNO = String.raw`[()+\-*/;%]`
/** ejemplo: "(STR + 1D10) × dagas" → ["(", "STR", "+", "1D10", ")", "*", "dagas"] */
export function trocear(texto: string): string[] {
  const s = texto.replace(/[×·]/g, '*').replace(/÷/g, '/').replace(/[−–]/g, '-')
  const pieza = new RegExp(`\\s*(${[DADO, NUMERO, PALABRA, SIGNO].join('|')})`, 'uy')
  const piezas: string[] = []
  while (pieza.lastIndex < s.length) {
    const desde = pieza.lastIndex
    const encontrada = pieza.exec(s)
    if (encontrada) {
      piezas.push(encontrada[1])
      continue
    }
    const resto = s.slice(desde).trim()
    if (!resto) break
    throw new Error(`No entiendo “${resto[0]}”`)
  }
  return piezas
}
