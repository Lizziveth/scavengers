/* pagina provisional para tests*/
import { Escenario } from '../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
export default function Inicio() {
  return (
    <>
      <title>Scavengers</title>
      <Escenario alto={520} />
      <Columna g={24} className="margen" style={{ paddingTop: 72 }}>
        <p className="t-lore suave">Bienvenid@ a</p>
        <h1 className="t-nombre">Scavengers</h1>
        <p className="t-lore" style={{ maxWidth: 420 }}>
          Hojas de personaje, mecánicas del mundo y la historia del rol
        </p>
        <Fila g={16}>
          <EnlaceBoton to="/personajes" tipo="primario">
            Ver personajes
          </EnlaceBoton>
          <EnlaceBoton to="/mecanicas">Ver mecánicas</EnlaceBoton>
        </Fila>
      </Columna>
    </>
  )
}
