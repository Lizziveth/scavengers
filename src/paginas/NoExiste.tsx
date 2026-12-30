import { Escenario, TituloDePagina } from '../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
export default function NoExiste() {
  return (
    <>
      <Escenario alto={392} />
      <Columna g={24} className="margen" style={{ paddingTop: 72 }}>
        <TituloDePagina titulo="Esta página no existe" />
        <p className="t-lore suave" style={{ maxWidth: 560 }}>
          Puede que se borrara, que esté oculta o que la dirección tenga una letra de
          más.
        </p>
        <Fila g={16}>
          <EnlaceBoton to="/" tipo="primario">
            Volver al inicio
          </EnlaceBoton>
          <EnlaceBoton to="/mecanicas">Buscar en Mecánicas</EnlaceBoton>
        </Fila>
      </Columna>
    </>
  )
}
