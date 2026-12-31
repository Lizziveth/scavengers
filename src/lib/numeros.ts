/** Pasa numeros con puntos y eso como 855450 pasa a 855.450, tmb con 4 cifras */
export function numero(n: number, decimales = 0) {
  const [entero, resto] = Math.abs(n).toFixed(decimales).split('.')
  const conPuntos = entero.replace(/\B(?=(\d{3})+$)/g, '.')
  const cola = resto?.replace(/0+$/, '')
  const signo = n < 0 && Number(entero + (resto ?? '')) > 0 ? '−' : ''
  return signo + conPuntos + (cola ? `,${cola}` : '')
}
/** "1.446" → 1446, "1,5" → 1.5 y "−2" → -2. Si no es un número, null */
export function leerNumero(texto: string) {
  const limpio = texto
    .trim()
    .replace('−', '-')
    .replace(/\.(?=\d{3}(\D|$))/g, '')
    .replace(',', '.')
  if (!limpio) return 0
  const n = Number(limpio)
  return Number.isFinite(n) ? n : null
}
/** 1000 pasa a +1.000 y -2 → −2 */
export function conSigno(n: number) {
  return n > 0 ? `+${numero(n)}` : numero(n)
}
/** porcentaj de a con respecto a b, entre 0 y 100 */
export function porcentaje(a: number, b: number) {
  return b > 0 ? Math.min(100, Math.max(0, (a / b) * 100)) : 0
}
