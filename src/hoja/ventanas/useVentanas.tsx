import { useState } from 'react'
import { useGuardarHoja } from '../../lib/hoja/guardar.ts'
import type { Ajustes, Hoja, Origen, Sigla } from '../../lib/hoja/tipos.ts'
import { AnadirOrigen } from './AnadirOrigen.tsx'
import { CambiarFit } from './CambiarFit.tsx'
import { CambiarOrigen } from './CambiarOrigen.tsx'
import { EditarElementos } from './EditarElementos.tsx'
import { ElegirFit } from './ElegirFit.tsx'
import { PonerFit } from './PonerFit.tsx'
import { SubirDeNivel } from './SubirDeNivel.tsx'
type Abierta =
  | { que: 'nivel' }
  /** Al editar la hoja, lo de ahora y dónde se apunta hasta que se guarde */
  | { que: 'elementos'; h?: Hoja; apunta?: (a: Partial<Ajustes>) => void }
  | { que: 'fit'; stat?: Sigla }
  | { que: 'pon-fit' }
  | { que: 'anade'; tipo: Origen['tipo'] }
  | { que: 'cambia-origen'; suyo: Hoja['origenes'][number] }
  | { que: 'cambia-fit'; suyo: Hoja['fits'][number] }
export function useVentanas(hoja: Hoja) {
  const [abierta, abre] = useState<Abierta | null>(null)
  const guardar = useGuardarHoja(hoja)
  const p = { hoja, cierra: () => abre(null) }
  let ventana = null
  if (abierta?.que === 'nivel') ventana = <SubirDeNivel {...p} />
  if (abierta?.que === 'elementos') {
    const alMomento = (ajustes: Partial<Ajustes>) =>
      void guardar({ ajustes: { ...hoja.ajustes, ...ajustes } })
    ventana = (
      <EditarElementos
        hoja={abierta.h ?? hoja}
        guarda={abierta.apunta ?? alMomento}
        cierra={p.cierra}
      />
    )
  }
  if (abierta?.que === 'fit') ventana = <ElegirFit {...p} stat={abierta.stat} />
  if (abierta?.que === 'pon-fit') ventana = <PonerFit {...p} />
  if (abierta?.que === 'anade') ventana = <AnadirOrigen {...p} tipo={abierta.tipo} />
  if (abierta?.que === 'cambia-origen') {
    ventana = <CambiarOrigen {...p} suyo={abierta.suyo} />
  }
  if (abierta?.que === 'cambia-fit') ventana = <CambiarFit {...p} suyo={abierta.suyo} />
  return { ventana, abre }
}
