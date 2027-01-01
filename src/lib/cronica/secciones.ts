import type { Cambio, TipoDeCambio } from './tipos.ts'
export type Seccion = {
  nombre: string
  cambios: Omit<Cambio, 'seccion'>[]
}
/** Junta los cambios seguidos que son de la misma sección */
export function aSecciones(cambios: Cambio[]): Seccion[] {
  const secciones: Seccion[] = []
  for (const { seccion, ...cambio } of cambios) {
    const ultima = secciones.at(-1)
    if (ultima?.nombre === seccion) ultima.cambios.push(cambio)
    else secciones.push({ nombre: seccion, cambios: [cambio] })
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
  for (const { tipo, n: suyas = 1 } of cambios) n[tipo] += suyas
  return n
}
