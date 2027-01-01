import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { coste, costeDeAnadir, fitsLibres } from '../../lib/hoja/fits.ts'
import { porEvolucion } from '../../lib/hoja/naturales.ts'
import { useFits } from '../../lib/hoja/pedir.ts'
import { NOMBRES, type Fit, type Hoja, type Sigla } from '../../lib/hoja/tipos.ts'
import { sinTildes } from '../../lib/formulas/piezas.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import { Peso } from '../../piezas/FilaDeFit.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { FitPropio } from './FitPropio.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type PropsFila = {
  f: Fit
  /** 300 puntos */
  cuesta?: string
  falta?: string
  elegido?: boolean
  elige?: () => void
}
function Elegible({ f, cuesta, falta, elegido, elige }: PropsFila) {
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
        {f.requisito && <span className="t-dato suave">{f.requisito}</span>}
      </span>
      {cuesta && <Badge>{cuesta}</Badge>}
    </button>
  )
}
/** stat: la estadística del fit libre. Sin ella, se añade uno natural */
type Props = { hoja: Hoja; stat?: Sigla; cierra: () => void }
export function ElegirFit({ hoja, stat, cierra }: Props) {
  const { data: fits = [] } = useFits(stat ? 'estadistica' : 'natural')
  const { anadeFit } = useAcciones(hoja)
  const [elegido, setElegido] = useState<Fit | null>(null)
  const [buscado, setBuscado] = useState('')
  const [creando, setCreando] = useState(false)
  const tiene = new Set(hoja.fits.map((f) => f.fit.id))
  const busca = sinTildes(buscado.trim())
  const quedan = (stat ? fits.filter((f) => f.stat === stat) : fits)
    .filter((f) => !tiene.has(f.id))
    .filter((f) =>
      sinTildes(`${f.nombre} ${f.requisito ?? ''} ${f.efecto}`).includes(busca),
    )
  const ordenados = porEvolucion(quedan)
  const puntos = stat ? fitsLibres(hoja, stat) : 0
  /** Por qué no se puede escoger todavía. Los naturales, siempre se puede */
  function falta(f: Fit) {
    if (!stat) return undefined
    if (!f.peso) return 'Falta su peso en Mecánicas. Lo pone un GM.'
    const cuesta = costeDeAnadir(hoja, f)
    if (cuesta <= puntos) return undefined
    return `Cuesta ${cuesta * 100} puntos y tienes ${Math.max(0, puntos) * 100} libres.`
  }
  const libres = ordenados.filter((f) => !falta(f))
  const bloqueados = ordenados.filter(falta)
  async function anade() {
    if (!elegido) return
    const gasta = elegido.peso ? String(coste(elegido.peso) * 100) : null
    if (await anadeFit(elegido, stat ? gasta : null)) cierra()
  }
  if (creando) return <FitPropio hoja={hoja} nombre={buscado.trim()} cierra={cierra} />
  return (
    <Ventana
      titulo={stat ? 'Elegir fit de estadística' : 'Añadir fit natural'}
      cierra={cierra}
      ancho={560}
    >
      {stat && (
        <p>
          Tienes {puntos * 100} puntos libres en {stat}. Una evolución pide también los
          puntos de la anterior.
        </p>
      )}
      <Busqueda
        valor={buscado}
        cambia={setBuscado}
        texto={stat ? `Buscar en ${NOMBRES[stat]}` : `Buscar entre los ${fits.length}`}
      />
      <div className="lista-de-fits">
        <Columna g={8}>
          <h3 className="t-dato suave">
            {libres.length ? 'Disponibles' : 'Ninguno disponible'}
          </h3>
          <div>
            {libres.map((f) => (
              <Elegible
                key={f.id}
                f={f}
                cuesta={stat && `${costeDeAnadir(hoja, f) * 100} puntos`}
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
                <Elegible key={f.id} f={f} falta={falta(f)} />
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
