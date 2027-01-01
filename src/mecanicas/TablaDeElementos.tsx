import { useState, type SyntheticEvent } from 'react'
import { danoDe, ELEMENTOS, nombreDeElemento } from '../lib/elementos.ts'
import { Elemento } from '../piezas/Elemento.tsx'
import { DICE } from './danos.ts'
import './TablaDeElementos.css'
const CLASE = { '2': 'doble', '½': 'mitad', '-': 'nada', '·': 'igual' }
type Par = [ataca: string, recibe: string]
type Props = { elegido: string; elige: (elemento: string) => void }
/** Los 22 contra los 22. La fila ataca y la columna recibe */
export function TablaDeElementos({ elegido, elige }: Props) {
  const [mirando, mira] = useState<Par | null>(null)
  const [fila, columna] = mirando ?? [elegido, '']
  const apunta = ({ target }: SyntheticEvent) => {
    const casilla = (target as HTMLElement).closest('td')
    if (!casilla) return
    const { f = '', c = '' } = casilla.dataset
    if (f !== mirando?.[0] || c !== mirando[1]) mira([f, c])
  }
  const dano = mirando && DICE[danoDe(...mirando)]
  return (
    <>
      <p className="lo-que-se-mira">
        {mirando && dano ? (
          <>
            <b>{nombreDeElemento(mirando[0])}</b> contra{' '}
            <b>{nombreDeElemento(mirando[1])}</b>: {dano.corto}
          </>
        ) : (
          <span className="suave">La fila ataca y la columna recibe.</span>
        )}
      </p>
      <div
        className="tabla-de-elementos"
        role="region"
        aria-label="Tabla de daño entre elementos"
        tabIndex={0}
      >
        <table
          onPointerOver={apunta}
          onClick={apunta}
          onPointerLeave={() => mira(null)}
        >
          <thead>
            <tr>
              <td />
              {ELEMENTOS.map((e) => (
                <th key={e} scope="col" className={e === columna ? 'mira' : ''}>
                  <span>{nombreDeElemento(e)}</span>
                  <Elemento clave={e} lado={32} />
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {ELEMENTOS.map((f) => (
              <tr key={f} className={f === fila ? 'mira' : ''}>
                <th scope="row">
                  <button type="button" onClick={() => elige(f)}>
                    <Elemento clave={f} lado={32} />
                    {nombreDeElemento(f)}
                  </button>
                </th>
                {ELEMENTOS.map((c) => {
                  const d = danoDe(f, c)
                  return (
                    <td
                      key={c}
                      data-f={f}
                      data-c={c}
                      className={c === columna ? 'mira' : ''}
                    >
                      <span className={`cuanto-dano ${CLASE[d]}`}>{DICE[d].signo}</span>
                    </td>
                  )
                })}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
