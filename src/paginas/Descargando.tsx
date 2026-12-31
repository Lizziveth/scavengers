import { Cargando } from '../piezas/EstadoDeLista.tsx'
/** Lo que se ve si se entra por una página que todavía se está descargando */
export function Descargando() {
  return (
    <div className="margen" style={{ paddingTop: 72, minHeight: 720 }}>
      <Cargando filas={6} />
    </div>
  )
}
