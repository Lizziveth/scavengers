import type { ReactNode } from 'react'
import './Cabecera.css'
type Props = {
  /** Hasta dónde llega el fondo, desde arriba de la página */
  alto: number
  /** Separación hasta las pestañas */
  arriba?: number
  g?: number
  children: ReactNode
}
export function Cabecera({ alto, arriba = 40, g = 24, children }: Props) {
  return (
    <header
      className="cabecera-de-wiki margen"
      style={{ minHeight: alto - 136, paddingTop: arriba, gap: g }}
    >
      <div className="fondo-escenario f-escenario" />
      {children}
    </header>
  )
}
