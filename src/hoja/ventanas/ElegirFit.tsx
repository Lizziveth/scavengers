import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { useGuardarHoja } from '../../lib/hoja/guardar.ts'
import { porEvolucion } from '../../lib/hoja/naturales.ts'
import { useFits } from '../../lib/hoja/pedir.ts'
import { puntosDeNivel } from '../../lib/hoja/stats.ts'
import type { Fit, Hoja, Sigla } from '../../lib/hoja/tipos.ts'
import { sinTildes } from '../../lib/formulas/piezas.ts'
import { numero } from '../../lib/numeros.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import { Peso } from '../../piezas/FilaDeFit.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { FitPropio } from './FitPropio.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type PropsFila = { f: Fit; falta?: string; elegido?: boolean; elige?: () => void }
function Elegible({ f, falta, elegido, elige }: PropsFila) {
  return (
    <button
      type="button"
      className="fila-fit elegible"
      aria-pressed={!!elegido}
      disabled={!!falta}
      onClick={elige}
    >
      <Peso n={f.peso ?? '[n]'} />
      <span className="texto">
        <span className="clave">{f.nombre}</span>
        <span className="suave">{falta ?? f.efecto}</span>
        {f.tipo === 'natural' && f.requisito && (
          <span className="t-dato suave">{f.requisito}</span>
        )}
      </span>
      {f.stat && <Badge>{f.stat}</Badge>}
    </button>
  )
}
/** stat: la estadística del fit libre. Sin ella, se añade uno natural */
type Props = { hoja: Hoja; stat?: Sigla; cierra: () => void }
export function ElegirFit({ hoja, stat, cierra }: Props) {
  const { data: fits = [] } = useFits(stat ? 'estadistica' : 'natural')
  const { anadeFit } = useAcciones(hoja)
  const guardar = useGuardarHoja(hoja)
  const [elegido, setElegido] = useState<Fit | null>(null)
  const [buscado, setBuscado] = useState('')
  const [creando, setCreando] = useState(false)
  const tiene = new Set(hoja.fits.map((f) => f.fit.id))
  const busca = sinTildes(buscado.trim())
  const quedan = (stat ? fits : porEvolucion(fits))
    .filter((f) => !tiene.has(f.id))
    .filter((f) =>
      sinTildes(`${f.nombre} ${f.requisito ?? ''} ${f.efecto}`).includes(busca),
    )
    .sort((a, b) => Number(b.stat === stat) - Number(a.stat === stat))
  const puntos = (f: Fit) => (f.stat ? puntosDeNivel(hoja.stats, f.stat) : 100)
  const libres = quedan.filter((f) => puntos(f) >= 100)
  const bloqueados = quedan.filter((f) => puntos(f) < 100)
  async function anade() {
    if (!elegido) return
    const centena = Math.floor(puntos(elegido) / 100) * 100
    if (!(await anadeFit(elegido, stat ? String(centena) : null))) return
    if (stat) {
      const fitsLibres = [...(hoja.ajustes.fitsLibres ?? [])]
      fitsLibres.splice(fitsLibres.indexOf(stat), 1)
      await guardar({ ajustes: { ...hoja.ajustes, fitsLibres } })
    }
    cierra()
  }
  if (creando) return <FitPropio hoja={hoja} nombre={buscado.trim()} cierra={cierra} />
  return (
    <Ventana
      titulo={stat ? 'Elegir fit de estadística' : 'Añadir fit natural'}
      cierra={cierra}
      ancho={560}
    >
      {stat && (
        <Fila g={16}>
          <Peso n={1} />
          <span>punto de fit libre, en {stat}</span>
        </Fila>
      )}
      {!stat && (
        <Busqueda
          valor={buscado}
          cambia={setBuscado}
          texto={`Buscar entre los ${fits.length}`}
        />
      )}
      <div className="lista-de-fits">
        <Columna g={8}>
          <h3 className="t-dato suave">Disponibles</h3>
          <div>
            {libres.map((f) => (
              <Elegible
                key={f.id}
                f={f}
                elegido={f === elegido}
                elige={() => setElegido(f)}
              />
            ))}
          </div>
        </Columna>
        {bloqueados.length > 0 && (
          <Columna g={8}>
            <h3 className="t-dato suave">Bloqueados</h3>
            <div>
              {bloqueados.map((f) => (
                <Elegible
                  key={f.id}
                  f={f}
                  falta={
                    `Requiere 100 puntos de nivel en ${f.stat}. ` +
                    `Tienes ${numero(puntos(f))}.`
                  }
                />
              ))}
            </div>
          </Columna>
        )}
      </div>
      {!stat && (
        <Fila g={16}>
          <span className="t-dato suave">¿No está en la lista?</span>
          <Accion onClick={() => setCreando(true)}>+ Crear uno propio</Accion>
        </Fila>
      )}
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton tipo="primario" disabled={!elegido} onClick={anade}>
          {elegido ? `Elegir ${elegido.nombre}` : 'Elegir fit'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
