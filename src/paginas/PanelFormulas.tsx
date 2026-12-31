import { TituloDePagina } from '../marco/TituloDePagina.tsx'
import { Cabecera } from '../mecanicas/Cabecera.tsx'
import { FormulasPendientes } from '../panel/FormulasPendientes.tsx'
export default function PanelFormulas() {
  return (
    <>
      <Cabecera alto={280}>
        <TituloDePagina titulo="Mecánicas" />
      </Cabecera>
      <div className="margen" style={{ paddingTop: 56 }}>
        <FormulasPendientes />
      </div>
    </>
  )
}
