/** variantes de boon*/
export type Aspecto = {
  tipo?: 'primario' | 'secundario'
  /** 40 de alto en vez de 48 */
  bajo?: boolean
  /** ocupa todo el ancho (fill) */
  ancho?: boolean
}
export function clasesDeBoton({ tipo, bajo, ancho }: Aspecto, extra?: string) {
  return ['boton', tipo === 'primario' && tipo, bajo && 'bajo', ancho && 'ancho', extra]
    .filter(Boolean)
    .join(' ')
}
