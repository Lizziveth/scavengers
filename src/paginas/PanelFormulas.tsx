import { SoloGM } from '../marco/SoloGM.tsx'
import { TituloDePagina } from '../marco/TituloDePagina.tsx'
import { FormulasPendientes } from '../panel/FormulasPendientes.tsx'
import { Columna } from '../piezas/Caja.tsx'
export default function PanelFormulas() {
  return (
    <SoloGM>
      <Columna g={56} className="margen" style={{ paddingTop: 40 }}>
        <TituloDePagina titulo="Mecánicas" />
        <FormulasPendientes />
      </Columna>
    </SoloGM>
  )
}
