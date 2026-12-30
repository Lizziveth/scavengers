import type { TipoDeHabilidad } from '../lib/tipos.ts'
type Props = { lado?: number; color?: string; borde?: string; className?: string }
export function Rombo({ lado = 12, color = 'var(--laton)', borde, className }: Props) {
  const m = lado / 2
  const b = borde ? 0.5 : 0
  return (
    <svg
      width={lado}
      height={lado}
      className={className}
      style={{ display: 'block', flex: 'none' }}
      aria-hidden="true"
    >
      <polygon
        points={`${m},${b} ${lado - b},${m} ${m},${lado - b} ${b},${m}`}
        fill={color}
        stroke={borde}
      />
    </svg>
  )
}
type PropsGema = { tipo: TipoDeHabilidad; ancho?: number; alto?: number }
export function Gema({ tipo, ancho = 12, alto = 14 }: PropsGema) {
  return (
    <svg
      width={ancho}
      height={alto}
      viewBox="0 0 12 14"
      preserveAspectRatio="none"
      style={{ display: 'block', flex: 'none' }}
      aria-hidden="true"
    >
      <polygon points="6,0 12,3.5 12,10.5 6,14 0,10.5 0,3.5" fill={`var(--${tipo})`} />
    </svg>
  )
}
