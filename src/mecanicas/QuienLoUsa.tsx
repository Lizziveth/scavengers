import { useState } from 'react'
import { USOS, usoDe, useUsos, type Uso } from '../lib/mecanicas/usos.ts'
import { useQuien } from '../lib/quien.ts'
import { Fila } from '../piezas/Caja.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { Selector } from '../piezas/Selector.tsx'
const NO_GUARDADO = 'No se ha guardado. Vuelve a intentarlo'
/** Si un elementalista puede usar ese elemento. El GM lo cambia aquí mismo */
export function QuienLoUsa({ elemento }: { elemento: string }) {
  const { esGM } = useQuien()
  const { usos, cargado, cambia } = useUsos()
  const [error, setError] = useState('')
  if (!cargado) return null
  const uso = usoDe(usos, elemento)
  if (!esGM) return <p className="suave">Elementalista: {USOS[uso].toLowerCase()}.</p>
  return (
    <Selector
      etiqueta="Un elementalista"
      opciones={Object.entries(USOS)}
      value={uso}
      error={error}
      onChange={async ({ target }) =>
        setError((await cambia(elemento, target.value as Uso)) ? '' : NO_GUARDADO)
      }
    />
  )
}
/** Lo mismo para una fusión: puede o no puede */
export function FusionQueSeUsa({ clave, nombre }: { clave: string; nombre: string }) {
  const { esGM } = useQuien()
  const { usos, cargado, cambia } = useUsos()
  const [error, setError] = useState('')
  const puede = usoDe(usos, clave) !== 'no'
  if (!cargado || (!esGM && puede)) return null
  if (!esGM) return <p className="t-dato suave">Un elementalista no puede usarla.</p>
  return (
    <Fila g={12} className="t-dato suave">
      <Interruptor
        nombre={`Un elementalista puede usar ${nombre}`}
        encendido={puede}
        cambia={async (si) =>
          setError((await cambia(clave, si ? 'inicio' : 'no')) ? '' : NO_GUARDADO)
        }
      />
      {error || `Un elementalista ${puede ? 'puede' : 'no puede'} usarla`}
    </Fila>
  )
}
