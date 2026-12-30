import type { ReactNode } from 'react'
import { Fila } from '../piezas/Caja.tsx'
type Props = { titulo: string; recuento?: string; children?: ReactNode }
export function TituloDePagina({ titulo, recuento, children }: Props) {
  return (
    <Fila g={24} reparte="space-between" className="titulo-de-pagina">
      <title>{`${titulo}, Scavengers`}</title>
      <Fila g={16} alinea="baseline">
        <h1 className="t-titulo">{titulo}</h1>
        {recuento && <p className="suave">{recuento}</p>}
      </Fila>
      {children}
    </Fila>
  )
}
/** El fondo degradado de arriba. Cada pantalla dice su altura */
export function Escenario({ alto }: { alto: number }) {
  return <div className="escenario f-escenario" style={{ height: alto }} />
}
