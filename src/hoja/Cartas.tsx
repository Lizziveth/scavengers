import { cartasDe, nombreCorto, ranuras } from '../lib/hoja/equipo.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { FilaDeFit } from '../piezas/FilaDeFit.tsx'
import type { Colocada } from './ventanas/EditarCarta.tsx'
type Props = {
  hoja: Hoja
  /** Sin carta, añade una */
  carta?: (c?: Colocada) => void
  conjunto?: (cual?: number) => void
}
export function Cartas({ hoja, carta, conjunto }: Props) {
  const cartas = cartasDe(hoja)
  const conjuntos = hoja.ajustes.conjuntos ?? []
  const mitad = Math.ceil(cartas.length / 2)
  const vacio = !cartas.length && !conjuntos.length
  return (
    <Columna g={vacio ? 32 : 48}>
      <Columna g={16} className={cartas.length ? '' : 'apartado-vacio'}>
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">Cartas</h2>
          <Fila g={16}>
            {cartas.length > 0 && (
              <span className="t-dato suave">
                {cartas.length} cartas, {ranuras(hoja.objetos)} ranuras
              </span>
            )}
            {carta && (
              <Accion aria-label="Añadir carta" onClick={() => carta()}>
                + Añadir
              </Accion>
            )}
          </Fila>
        </Fila>
        {cartas.length > 0 && (
          <div className="dos-columnas">
            {[cartas.slice(0, mitad), cartas.slice(mitad)].map((lado, i) => (
              <div key={i}>
                {lado.map((c) => (
                  <FilaDeFit
                    key={`${c.objeto.id}-${c.ranura}`}
                    nombre={c.carta.nombre}
                    efecto={c.carta.efecto}
                    etiqueta={nombreCorto(c.objeto)}
                    alPulsar={carta && (() => carta(c))}
                  />
                ))}
              </div>
            ))}
          </div>
        )}
      </Columna>
      <Columna className={conjuntos.length ? '' : 'apartado-vacio'}>
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">Efectos de conjunto</h2>
          {conjunto && !conjuntos.length && (
            <Accion aria-label="Añadir conjunto" onClick={() => conjunto()}>
              + Añadir
            </Accion>
          )}
        </Fila>
        {conjuntos.map((c, i) => (
          <FilaDeFit
            key={c.nombre}
            nombre={c.nombre}
            efecto={c.efecto}
            etiqueta={c.piezas}
            alPulsar={conjunto && (() => conjunto(i))}
          />
        ))}
      </Columna>
    </Columna>
  )
}
