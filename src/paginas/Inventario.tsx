import { useState } from 'react'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { Cartas } from '../hoja/Cartas.tsx'
import { Companeros } from '../hoja/Companeros.tsx'
import { Mochila } from '../hoja/Mochila.tsx'
import { Puesto } from '../hoja/Puesto.tsx'
import { TablaDeEquipo } from '../hoja/TablaDeEquipo.tsx'
import { EditarCarta, type Colocada } from '../hoja/ventanas/EditarCarta.tsx'
import { EditarCompanero } from '../hoja/ventanas/EditarCompanero.tsx'
import { EditarConjunto } from '../hoja/ventanas/EditarConjunto.tsx'
import { EditarObjeto } from '../hoja/ventanas/EditarObjeto.tsx'
import { EquipoPuesto } from '../hoja/ventanas/EquipoPuesto.tsx'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { equipadoEn, paraPuesto, PUESTOS } from '../lib/hoja/equipo.ts'
import type { Companero, Objeto } from '../lib/hoja/tipos.ts'
import { useQuien } from '../lib/quien.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
type Abierta =
  | { que: 'equipo' }
  | { que: 'objeto'; objeto?: Objeto; puesto?: string }
  | { que: 'carta'; colocada?: Colocada }
  | { que: 'conjunto'; cual?: number }
  | { que: 'companero'; companero?: Companero }
export default function Inventario() {
  const hoja = useHojaActual()
  const puede = useQuien().puedeEditar(hoja.dueno)
  const [abierta, setAbierta] = useState<Abierta | null>(null)
  const abre = (a: Abierta) => setAbierta(a)
  const p = { hoja, cierra: () => setAbierta(null) }
  const llenos = PUESTOS.filter((x) => equipadoEn(hoja.objetos, x)).length
  const recuento = `${llenos} de ${PUESTOS.length} puestos llenos`
  /** Un puesto lleno abre su pieza. Uno vacío, lo que hay guardado o una nueva */
  function pulsa(puesto: string, objeto?: Objeto) {
    if (objeto) abre({ que: 'objeto', objeto })
    else if (paraPuesto(hoja.objetos, puesto).length) abre({ que: 'equipo' })
    else abre({ que: 'objeto', puesto })
  }
  return (
    <div className="margen">
      <title>{`${hoja.nombre}, inventario, Scavengers`}</title>
      <CabeceraCompacta hoja={hoja} />
      <Columna g={72}>
        <Columna g={24}>
          <Fila g={16} alinea="baseline">
            <h2 className="t-titulo-medio">Equipo</h2>
            {puede ? (
              <button
                type="button"
                className="recuento"
                title="Cambiar el equipo puesto"
                onClick={() => abre({ que: 'equipo' })}
              >
                {recuento}
              </button>
            ) : (
              <span className="suave">{recuento}</span>
            )}
          </Fila>
          <div className="relicario f-superficie">
            {PUESTOS.map((x) => {
              const objeto = equipadoEn(hoja.objetos, x)
              return (
                <Puesto
                  key={x}
                  puesto={x}
                  objeto={objeto}
                  alPulsar={puede ? () => pulsa(x, objeto) : undefined}
                />
              )
            })}
          </div>
        </Columna>
        {llenos > 0 && (
          <Columna g={16}>
            <h2 className="t-titulo-medio">Lo que suma cada pieza</h2>
            <TablaDeEquipo
              hoja={hoja}
              edita={puede ? (objeto) => abre({ que: 'objeto', objeto }) : undefined}
            />
          </Columna>
        )}
        <div className="cuerpo-basico" style={{ paddingTop: 0 }}>
          <Cartas
            hoja={hoja}
            carta={puede ? (colocada) => abre({ que: 'carta', colocada }) : undefined}
            conjunto={puede ? (cual) => abre({ que: 'conjunto', cual }) : undefined}
          />
          <Mochila
            hoja={hoja}
            puede={puede}
            edita={puede ? (objeto) => abre({ que: 'objeto', objeto }) : undefined}
          />
        </div>
        <Companeros
          hoja={hoja}
          edita={
            puede ? (companero) => abre({ que: 'companero', companero }) : undefined
          }
        />
      </Columna>
      {abierta?.que === 'equipo' && <EquipoPuesto {...p} />}
      {abierta?.que === 'objeto' && (
        <EditarObjeto {...p} objeto={abierta.objeto} puesto={abierta.puesto} />
      )}
      {abierta?.que === 'carta' && <EditarCarta {...p} colocada={abierta.colocada} />}
      {abierta?.que === 'conjunto' && <EditarConjunto {...p} cual={abierta.cual} />}
      {abierta?.que === 'companero' && (
        <EditarCompanero {...p} companero={abierta.companero} />
      )}
    </div>
  )
}
