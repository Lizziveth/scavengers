import { susConjuntos } from '../lib/hoja/conjuntos.ts'
import { cartasDe, nombreCorto, ranuras } from '../lib/hoja/equipo.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { bonosDe } from '../lib/mecanicas/objeto.ts'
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
  const sets = susConjuntos(hoja)
  const mitad = Math.ceil(cartas.length / 2)
  const vacio = !cartas.length && !conjuntos.length && !sets.length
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
      <Columna className={conjuntos.length + sets.length ? '' : 'apartado-vacio'}>
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">Efectos de conjunto</h2>
          {conjunto && (
            <Accion aria-label="Añadir conjunto" onClick={() => conjunto()}>
              + Añadir
            </Accion>
          )}
        </Fila>
        {sets.map((c) => (
          <FilaDeFit
            key={c.id}
            nombre={c.nombre}
            efecto={[
              bonosDe(c)
                .map((b) => b.join(' '))
                .join(', '),
              c.efecto,
            ]
              .filter(Boolean)
              .join('. ')}
            etiqueta={c.completo ? 'Completo' : `${c.tiene} de ${c.total} piezas`}
            apagada={!c.completo}
            a={`/mecanicas/objetos?set=${encodeURIComponent(c.nombre)}`}
          />
        ))}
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
