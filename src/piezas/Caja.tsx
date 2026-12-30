import type { ComponentProps, CSSProperties } from 'react'
type Props = ComponentProps<'div'> & {
  /**el gap */
  g?: number
  /**alineamiento*/
  alinea?: CSSProperties['alignItems']
  /**justificar texto*/
  reparte?: CSSProperties['justifyContent']
  /** fill content*/
  llena?: boolean
}
function caja(
  direccion: 'row' | 'column',
  { g, alinea, reparte, llena, ...resto }: Props,
) {
  const estilo: CSSProperties = {
    display: 'flex',
    flexDirection: direccion,
    gap: g,
    alignItems: alinea,
    justifyContent: reparte,
    ...(llena && { flex: '1 1 0', minWidth: 0 }),
    ...resto.style,
  }
  return <div {...resto} style={estilo} />
}
/**estilo autolayout figma H*/
export function Fila(p: Props) {
  return caja('row', { alinea: 'center', ...p })
}
/** estilo autolayout figma V*/
export function Columna(p: Props) {
  return caja('column', p)
}
