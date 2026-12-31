/** El tamaño del nombre de la página. caben: cuántas letras entran en el más grande */
export function letraDelNombre(nombre: string, caben: number) {
  if (nombre.length <= caben) return 'nombre-enorme'
  return nombre.length <= caben * 1.35 ? 'nombre-enorme mediano' : 't-nombre'
}
