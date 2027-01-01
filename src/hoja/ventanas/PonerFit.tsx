import { useState } from 'react'
import { coincide } from '../../lib/buscar.ts'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useFitsDe, useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Fit, Hoja } from '../../lib/hoja/tipos.ts'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Boton } from '../../piezas/Boton.tsx'
import { Vacio } from '../../piezas/EstadoDeLista.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = { hoja: Hoja; cierra: () => void }
/** Un GM pone en la hoja un fit de su clase o raza que no le ha llegado solo */
export function PonerFit({ hoja, cierra }: Props) {
  const { data: todos = [] } = useOrigenes()
  const { data: fits } = useFitsDe([
    ...new Set(
      hoja.origenes.flatMap(({ origen }) => camino(origen, todos).map((o) => o.id)),
    ),
  ])
  const { anadeFit } = useAcciones(hoja)
  const [buscado, setBuscado] = useState('')
  const [elegido, setElegido] = useState<Fit | null>(null)
  const tiene = new Set((hoja.fitsGuardados ?? hoja.fits).map((f) => f.fit.id))
  const deQuien = (f: Fit) => todos.find((o) => o.id === f.origen_id)?.nombre
  const quedan = fits?.filter(
    (f) => !tiene.has(f.id) && coincide(buscado, f.nombre, f.efecto, deQuien(f)),
  )
  async function anade() {
    if (elegido && (await anadeFit(elegido, null))) cierra()
  }
  return (
    <Ventana titulo="Añadir fit de clase o raza" cierra={cierra} ancho={560}>
      <Busqueda valor={buscado} cambia={setBuscado} texto="Buscar un fit" />
      {quedan?.length === 0 && (
        <Vacio>{buscado ? 'Ninguno se llama así.' : 'Ya los tiene todos.'}</Vacio>
      )}
      <div className="lista-de-fits">
        <div>
          {quedan?.map((f) => (
            <button
              key={f.id}
              type="button"
              className="fila-fit elegible"
              aria-pressed={f === elegido}
              onClick={() => setElegido(f)}
            >
              <span className="texto">
                <span className="clave">{f.nombre}</span>
                <span className="suave">{f.efecto}</span>
                <span className="t-dato suave">
                  {[deQuien(f), f.elemento].filter(Boolean).join(', ')}
                </span>
              </span>
            </button>
          ))}
        </div>
      </div>
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton tipo="primario" disabled={!elegido} onClick={anade}>
          {elegido ? `Añadir ${elegido.nombre}` : 'Añadir fit'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
