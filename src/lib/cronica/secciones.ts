import type { Cambio, TipoDeCambio } from './tipos.ts'
export type Seccion = {
  nombre: string
  cambios: { tipo: TipoDeCambio; texto: string }[]
}
/** Junta los cambios seguidos que son de la misma sección */
export function aSecciones(cambios: Cambio[]): Seccion[] {
  const secciones: Seccion[] = []
  for (const { seccion, tipo, texto } of cambios) {
    const ultima = secciones.at(-1)
    if (ultima?.nombre === seccion) ultima.cambios.push({ tipo, texto })
    else secciones.push({ nombre: seccion, cambios: [{ tipo, texto }] })
  }
  return secciones
}
/** Lo contrario, sin las líneas vacías */
export function aCambios(secciones: Seccion[]): Cambio[] {
  return secciones.flatMap(({ nombre, cambios }) =>
    cambios
      .filter((c) => c.texto.trim())
      .map((c) => ({ ...c, texto: c.texto.trim(), seccion: nombre.trim() })),
  )
}
export function cuantos(cambios: Cambio[]) {
  const n: Record<TipoDeCambio, number> = { '+': 0, '~': 0, '-': 0 }
  for (const { tipo } of cambios) n[tipo]++
  return n
}
/** v1.4 → v1.5. Si no acaba en número, se le añade .1 */
export function siguienteVersion(version = 'v0.9') {
  const [, antes, numero] = /^(.*?)(\d+)$/.exec(version) ?? []
  return numero ? `${antes}${Number(numero) + 1}` : `${version}.1`
}
