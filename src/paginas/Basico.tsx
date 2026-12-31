import { useSearchParams } from 'react-router'
import { CabeceraGrande } from '../hoja/CabeceraGrande.tsx'
import { EdicionDeBasico } from '../hoja/EdicionDeBasico.tsx'
import { Fits } from '../hoja/Fits.tsx'
import { FitsVacios } from '../hoja/FitsVacios.tsx'
import { Identidad } from '../hoja/Identidad.tsx'
import { Origenes } from '../hoja/Origenes.tsx'
import { Placa } from '../hoja/Placa.tsx'
import { useVentanas } from '../hoja/ventanas/useVentanas.tsx'
import { useHojaActual } from '../lib/hoja/actual.ts'
import type { Hoja, Sigla } from '../lib/hoja/tipos.ts'
import { useQuien } from '../lib/quien.ts'
export default function Basico() {
  const hoja = useHojaActual()
  const puede = useQuien().puedeEditar(hoja.dueno)
  const [notas] = useSearchParams()
  if (puede && notas.has('editar')) return <EdicionDeBasico hoja={hoja} />
  return <VistaDeBasico hoja={hoja} puede={puede} />
}
function VistaDeBasico({ hoja, puede }: { hoja: Hoja; puede: boolean }) {
  const sinFits = !hoja.fits.length && !hoja.ajustes.fitsLibres?.length
  const { ventana, abre } = useVentanas(hoja)
  const elige = puede ? (stat?: Sigla) => abre({ que: 'fit', stat }) : undefined
  const sube = puede ? () => abre({ que: 'nivel' }) : undefined
  return (
    <>
      <title>{`${hoja.nombre}, Scavengers`}</title>
      <CabeceraGrande hoja={hoja} sube={sube} />
      <div className="margen">
        <Placa hoja={hoja} />
        <div className="cuerpo-basico">
          {sinFits ? (
            <FitsVacios anadeNatural={elige && (() => elige())} />
          ) : (
            <Fits hoja={hoja} elige={elige} />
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
