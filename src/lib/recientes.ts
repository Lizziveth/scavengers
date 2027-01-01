const CLAVE = 'hojas-recientes'
/** Las últimas hojas abiertas en este navegador. La última, primero */
function recientes(): string[] {
  try {
    return JSON.parse(localStorage.getItem(CLAVE) ?? '[]')
  } catch {
    return []
  }
}
export function recuerda(slug: string) {
  const lista = [slug, ...recientes().filter((s) => s !== slug)].slice(0, 20)
  try {
    localStorage.setItem(CLAVE, JSON.stringify(lista))
  } catch {
    // Sin sitio donde apuntarlo, se ordena por el último cambio
  }
}
type ConFecha = { slug: string; actualizado: string }
/** La última que abriste, primero. Las demás, por su último cambio */
export function porRecientes<T extends ConFecha>(hojas: T[]) {
  const abiertas = recientes()
  const sitio = ({ slug }: T) => abiertas.indexOf(slug) + 1 || 999
  return [...hojas].sort(
    (a, b) => sitio(a) - sitio(b) || b.actualizado.localeCompare(a.actualizado),
  )
}
