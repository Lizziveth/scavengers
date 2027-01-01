import { useSearchParams } from 'react-router'
import { CabeceraGrande } from '../hoja/CabeceraGrande.tsx'
import { EdicionDeBasico } from '../hoja/EdicionDeBasico.tsx'
import { Fits } from '../hoja/Fits.tsx'
import { FitsVacios } from '../hoja/FitsVacios.tsx'
import { Identidad } from '../hoja/Identidad.tsx'
import { Origenes } from '../hoja/Origenes.tsx'
import { Placa } from '../hoja/Placa.tsx'
import { useVentanas } from '../hoja/ventanas/useVentanas.tsx'
import { useEdicion } from '../lib/ancho.ts'
import { todosLosLibres } from '../lib/hoja/fits.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import type { Hoja, Sigla } from '../lib/hoja/tipos.ts'
export default function Basico() {
  const hoja = useHojaActual()
  const puede = useEdicion(hoja.dueno)
  const [notas] = useSearchParams()
  if (puede && notas.has('editar')) return <EdicionDeBasico hoja={hoja} />
  return <VistaDeBasico hoja={hoja} puede={puede} />
}
function VistaDeBasico({ hoja, puede }: { hoja: Hoja; puede: boolean }) {
  const sinFits = !hoja.fits.length && !todosLosLibres(hoja)
  const { ventana, abre } = useVentanas(hoja)
  const elige = puede ? (stat?: Sigla) => abre({ que: 'fit', stat }) : undefined
  const sube = puede ? () => abre({ que: 'nivel' }) : undefined
  return (
    <>
      <title>{`${hoja.nombre}, Scavengers`}</title>
      <CabeceraGrande
        hoja={hoja}
        sube={sube}
        elementos={puede ? () => abre({ que: 'elementos' }) : undefined}
      />
      <div className="margen">
        <Placa hoja={hoja} />
        <div className="cuerpo-basico">
          {sinFits ? (
            <FitsVacios anadeNatural={elige && (() => elige())} />
          ) : (
            <Fits
              hoja={hoja}
              elige={elige}
              pon={puede ? () => abre({ que: 'pon-fit' }) : undefined}
            />
          )}
          <aside>
            <Origenes
              hoja={hoja}
              anade={puede ? (tipo) => abre({ que: 'anade', tipo }) : undefined}
            />
            <Identidad hoja={hoja} puede={puede} />
          </aside>
        </div>
      </div>
      {ventana}
    </>
  )
}
