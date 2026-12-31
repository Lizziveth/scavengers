import type { ReactNode } from 'react'
type Props = {
  /** Qué pasa al pulsarlo. Sin esto es una caja normal */
  edita?: () => void
  /** Lo que oye quien usa un lector de pantalla: Editar Ariel */
  nombre: string
  className?: string
  children: ReactNode
}
/** Una línea que, si es tuya, se pulsa para editarla */
export function Pulsable({ edita, nombre, className = '', children }: Props) {
  if (!edita) return <div className={className}>{children}</div>
  return (
    <button
      type="button"
      className={`se-edita ${className}`}
      title={nombre}
      onClick={edita}
    >
      {children}
    </button>
  )
}
