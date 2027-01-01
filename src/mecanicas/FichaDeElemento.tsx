import { Link } from 'react-router'
import {
  danoDe,
  ELEMENTOS,
  FUSIONES,
  nombreDeElemento,
  type Dano,
} from '../lib/elementos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Elemento } from '../piezas/Elemento.tsx'
import { Filtros } from '../piezas/Filtro.tsx'
import { Texto } from '../piezas/Texto.tsx'
import { DICE } from './danos.ts'
import { QuienLoUsa } from './QuienLoUsa.tsx'
import './FichaDeElemento.css'
type Props = {
  elegido: string
  elige: (elemento: string) => void
  ataca: boolean
  cambia: (ataca: boolean) => void
  descripcion?: string
}
const SENTIDOS = { ataca: 'Cuando ataca', recibe: 'Cuando recibe' }
const CLASE = { '2': 'doble', '½': 'mitad' }
/** A quién le hace más y menos daño, y con quién se fusiona */
export function FichaDeElemento(p: Props) {
  const { elegido, elige, ataca, cambia, descripcion } = p
  const con = (d: Dano) =>
    ELEMENTOS.filter((e) => (ataca ? danoDe(elegido, e) : danoDe(e, elegido)) === d)
  const fusiones = FUSIONES.filter((f) => f.de.includes(elegido))
  return (
    <div className="ficha-de-elemento">
      <Columna g={8}>
        <h2 className="t-nombre" aria-live="polite">
          {nombreDeElemento(elegido)}
        </h2>
        {descripcion && (
          <p>
            <Texto>{descripcion}</Texto>
          </p>
        )}
        <QuienLoUsa key={elegido} elemento={elegido} />
      </Columna>
      <Filtros
        nombre="Qué se mira"
        opciones={SENTIDOS}
        elegido={ataca ? 'ataca' : 'recibe'}
        elige={(cual) => cambia(cual === 'ataca')}
      />
      {(['2', '½'] as const).map((d) => {
        const suyos = con(d)
        if (!suyos.length) return null
        return (
          <section key={d}>
            <h3 className="t-dato-fuerte">
              <span className={`cuanto-dano ${CLASE[d]}`} aria-hidden="true">
                {DICE[d].signo}
              </span>
              {ataca ? DICE[d].ataca : DICE[d].recibe}
            </h3>
            <Fila g={4} style={{ flexWrap: 'wrap' }}>
              {suyos.map((e) => (
                <button key={e} type="button" onClick={() => elige(e)}>
                  <Elemento clave={e} lado={28} />
                  {nombreDeElemento(e)}
                </button>
              ))}
            </Fila>
          </section>
        )
      })}
      {fusiones.length > 0 && (
        <section>
          <h3 className="t-dato-fuerte">Se fusiona con</h3>
          <ul>
            {fusiones.map((f) => {
              const otro = nombreDeElemento(f.de.find((e) => e !== elegido) ?? '')
              return (
                <li key={f.clave}>
                  <Link to={{ search: `?ver=${elegido}`, hash: f.clave }}>
                    <span>{otro}</span>
                    <i />
                    <Elemento clave={f.clave} lado={28} />
                    <b>{f.nombre}</b>
                  </Link>
                </li>
              )
            })}
          </ul>
        </section>
      )}
    </div>
  )
}
