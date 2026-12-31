import { useState } from 'react'
import type { Hoja, Origen, Sigla } from '../../lib/hoja/tipos.ts'
import { AnadirOrigen } from './AnadirOrigen.tsx'
import { CambiarFit } from './CambiarFit.tsx'
import { CambiarOrigen } from './CambiarOrigen.tsx'
import { ElegirFit } from './ElegirFit.tsx'
import { SubirDeNivel } from './SubirDeNIvel.tsx'
type Abierta =
  | { que: 'nivel' }
  | { que: 'fit'; stat?: Sigla }
  | { que: 'anade'; tipo: Origen['tipo'] }
  | { que: 'cambia-origen'; suyo: Hoja['origenes'][number] }
  | { que: 'cambia-fit'; suyo: Hoja['fits'][number] }
export function useVentanas(hoja: Hoja) {
  const [abierta, abre] = useState<Abierta | null>(null)
  const p = { hoja, cierra: () => abre(null) }
  let ventana = null
  if (abierta?.que === 'nivel') ventana = <SubirDeNivel {...p} />
  if (abierta?.que === 'fit') ventana = <ElegirFit {...p} stat={abierta.stat} />
  if (abierta?.que === 'anade') ventana = <AnadirOrigen {...p} tipo={abierta.tipo} />
  if (abierta?.que === 'cambia-origen') {
    ventana = <CambiarOrigen {...p} suyo={abierta.suyo} />
  }
  if (abierta?.que === 'cambia-fit') ventana = <CambiarFit {...p} suyo={abierta.suyo} />
  return { ventana, abre }
}
