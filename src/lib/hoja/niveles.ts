/** Desde qué nivel y cuánto sube lo que cuesta el siguiente */
const SALTOS = [
  [1, 50],
  [10, 100],
  [20, 150],
  [30, 200],
  [40, 250],
  [50, 300],
  [60, 350],
  [70, 400],
  [80, 450],
  [90, 500],
  [99, 550],
  [110, 600],
  [120, 700],
  [130, 800],
  [140, 900],
  [150, 1000],
  [200, 1200],
  [220, 1400],
  [240, 1600],
  [260, 1800],
  [280, 2000],
  [299, 2500],
  [350, 3000],
]
/** Experiencia para pasar de este nivel al siguiente: del 127 al 128, 44.000 */
export function paraSubir(nivel: number) {
  let total = 100
  SALTOS.forEach(([desde, salto], i) => {
    const hasta = SALTOS[i + 1]?.[0] ?? Infinity
    total += Math.max(0, Math.min(nivel, hasta) - desde) * salto
  })
  return total
}
/** Suma experiencia y sube todos los niveles que toquen */
export function sumarExperiencia(nivel: number, xp: number, gana: number) {
  let queda = xp + gana
  let nuevo = nivel
  while (queda >= paraSubir(nuevo)) queda -= paraSubir(nuevo++)
  return { nivel: nuevo, xp: queda }
}
/** Puntos de estadística por nivel, de diez en diez: 10 hasta el 10, 15 hasta el 20… */
const POR_DECENA = [10, 15, 20, 25, 30, 35, 40, 100, 150, 200, 250, 300, 350, 400, 450]
export function puntosDelNivel(nivel: number) {
  return POR_DECENA[Math.min(Math.floor((nivel - 1) / 10), POR_DECENA.length - 1)]
}
/** Todos los que se han ganado desde el nivel 1: en el 127, 14.190 */
export function puntosDeStat(nivel: number) {
  let total = 0
  for (let n = 2; n <= nivel; n++) total += puntosDelNivel(n)
  return total
}
