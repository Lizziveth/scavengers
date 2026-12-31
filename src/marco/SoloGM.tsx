import type { ReactNode } from 'react'
import { useQuien } from '../lib/quien.ts'
import NoExiste from '../paginas/NoExiste.tsx'
import { Cargando } from '../piezas/EstadoDeLista.tsx'
export function SoloGM({ children }: { children: ReactNode }) {
  const { esGM, estado } = useQuien()
  if (esGM) return children
  if (estado !== 'cargando') return <NoExiste />
  return (
    <div className="margen" style={{ paddingTop: 56 }}>
      <Cargando filas={6} />
    </div>
  )
}
