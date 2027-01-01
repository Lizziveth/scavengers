import { useCallback, useRef, useState } from 'react'
import { useNavigate } from 'react-router'
import { useAvisar } from '../lib/avisos.ts'
import { conBorrador, junta, type Borrador } from '../lib/hoja/borrador.ts'
import { useGuardarHoja } from '../lib/hoja/guardar.ts'
import {
  puntosDeCNS,
  reparte,
  tramosDe,
  type Tramos,
} from '../lib/hoja/constitucion.ts'
import { conDeStats, fitsGanados } from '../lib/hoja/stats.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { borrarImagen } from '../lib/imagen.ts'
import { Columna } from '../piezas/Caja.tsx'
import { SinGuardar } from '../piezas/SinGuardar.tsx'
import { AjustesDeHoja } from './AjustesDeHoja.tsx'
import { CabeceraEditable } from './CabeceraEditable.tsx'
import { Constitucion } from './Constitucion.tsx'
import { Fits } from './Fits.tsx'
import { IdentidadEditable } from './IdentidadEditable.tsx'
import { Origenes } from './Origenes.tsx'
import { TablaDeStats } from './TablaDeStats.tsx'
import { useVentanas } from './ventanas/useVentanas.tsx'
export function EdicionDeBasico({ hoja }: { hoja: Hoja }) {
  const [borrador, setBorrador] = useState<Borrador>({})
  const [guardando, setGuardando] = useState(false)
  const [bases, setBases] = useState(!Object.values(hoja.stats).some((p) => p.base))
  const pendiente = useRef(false)
  const guardar = useGuardarHoja(hoja)
  const { ventana, abre } = useVentanas(hoja)
  const avisar = useAvisar()
  const navega = useNavigate()
  const h = conBorrador(hoja, borrador)
  /** Los tramos de CNS antes de tocar la tabla */
  const [tramos, setTramos] = useState(() => tramosDe(hoja))
  const cambia = (cambios: Borrador) => {
    pendiente.current = true
    setBorrador((antes) => junta(hoja, antes, cambios))
  }
  function cambiaStats(stats: Hoja['stats']) {
    const puntos = puntosDeCNS({ stats })
    const cambiaCNS = puntos !== puntosDeCNS(h)
    const constitucion = reparte(tramos, puntos, hoja.nivel)
    cambia({ stats, ...(cambiaCNS && { ajustes: { constitucion } }) })
  }
  function coloca(constitucion: Tramos) {
    setTramos(constitucion)
    cambia({ ajustes: { constitucion } })
  }
  async function guarda() {
    if (!h.nombre.trim()) return
    setGuardando(true)
    const ganados = fitsGanados(hoja.stats, h.stats)
    const fitsLibres = [...(h.ajustes.fitsLibres ?? []), ...ganados]
    const bien = await guardar({
      ...borrador,
      stats: h.stats,
      recursos: conDeStats(hoja, h),
      ajustes: { ...h.ajustes, fitsLibres, constitucion: tramosDe(h) },
    })
    setGuardando(false)
    if (!bien) return
    if (borrador.imagen) borrarImagen(hoja.imagen)
    pendiente.current = false
    const extra = ganados.length ? `. Fits libres nuevos: ${ganados.join(', ')}` : ''
    avisar({ tipo: 'bien', texto: `Hoja guardada${extra}` })
    navega(`/personajes/${hoja.slug}`)
  }
  return (
    <>
      <title>{`${hoja.nombre}, edición, Scavengers`}</title>
      <CabeceraEditable
        hoja={h}
        cambia={cambia}
        sube={() => abre({ que: 'nivel' })}
        guarda={guarda}
        guardando={guardando}
      />
      <div className="margen">
        <TablaDeStats hoja={h} bases={bases} cambia={cambiaStats} />
        <div className="cuerpo-basico">
          <Columna g={8}>
            <Fits
              hoja={h}
              elige={(stat) => abre({ que: 'fit', stat })}
              cambia={(suyo) => abre({ que: 'cambia-fit', suyo })}
            />
            <Constitucion hoja={h} cambia={cambia} coloca={coloca} />
            <AjustesDeHoja
              hoja={h}
              cambia={cambia}
              bases={bases}
              cambiaBases={setBases}
            />
          </Columna>
          <aside>
            <Origenes
              hoja={h}
              anade={(tipo) => abre({ que: 'anade', tipo })}
              cambia={(suyo) => abre({ que: 'cambia-origen', suyo })}
            />
            <IdentidadEditable
              identidad={h.identidad}
              cambia={(identidad) => cambia({ identidad })}
            />
          </aside>
        </div>
      </div>
      {ventana}
      <SinGuardar hay={useCallback(() => pendiente.current, [])} />
    </>
  )
}
