import { todosLosLibres } from '../lib/hoja/fits.ts'
import { puntosDeStat } from '../lib/hoja/niveles.ts'
import {
  coste,
  partesDe,
  puntosRepartidos,
  secundarias,
  total,
} from '../lib/hoja/stats.ts'
import { NOMBRES, SIGLAS, type Hoja, type Partes } from '../lib/hoja/tipos.ts'
import type { Sigla } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { Columna } from '../piezas/Caja.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { Peso } from '../piezas/FilaDeFit.tsx'
import { Numero } from '../piezas/Numero.tsx'
import { Clave } from '../piezas/Texto.tsx'
const COLUMNAS = 'Base,Nivel,Evo,Bonos,Equipo,Armas,De 20'.split(',')
const VACIA: Partes = { base: 0, nivel: 0, evo: 0, bonos: 0 }
/** Lo máximo que se pone en Nivel. Después van a De 20 */
const TOPE = 700
type Props = {
  hoja: Hoja
  /** La base se tira una vez. Solo se abre al empezar o desde los ajustes */
  bases: boolean
  cambia: (stats: Hoja['stats']) => void
}
export function TablaDeStats({ hoja, bases, cambia }: Props) {
  const { stats, ajustes } = hoja
  const ganados = puntosDeStat(hoja.nivel)
  const repartidos = puntosRepartidos(stats)
  const quedan = ganados - repartidos
  // "INT se divide entre 2: Bendición del dios yopuka." Lo de detrás es un fit
  const [nota, fit] = (ajustes.notaDeStats ?? '').replace(/\.$/, '').split(': ')
  const { DEF, MDEF, ASPD, Movimiento } = secundarias(hoja)
  function celda(s: Sigla, parte: keyof Partes, nombre: string) {
    const valor = stats[s]?.[parte] ?? 0
    return (
      <Numero
        aria-label={`${s}, ${nombre}`}
        aria-invalid={parte === 'nivel' && valor > TOPE * coste(s)}
        valor={valor}
        cero={parte === 'de20' ? '—' : undefined}
        decimales={0}
        cambia={(n) => cambia({ ...stats, [s]: { ...VACIA, ...stats[s], [parte]: n } })}
      />
    )
  }
  return (
    <section className="placa editable f-superficie" aria-label="Estadísticas">
      <div>
        <div className="fila-stat titulos t-dato suave">
          <span>Estadística</span>
          {COLUMNAS.map((c) => (
            <span key={c}>{c}</span>
          ))}
          <span>Total</span>
        </div>
        {SIGLAS.map((s) => {
          const p = partesDe(hoja, s)
          const ataque = s === 'ATK' || s === 'MATK'
          const fija = (n: number, que: string, donde: string) => (
            <Numero
              valor={n}
              aria-label={`${s}, ${que}`}
              decimales={0}
              title={donde}
              tabIndex={-1}
            />
          )
          return (
            <div key={s} className="fila-stat">
              <span>
                <b className="t-boton laton">{s}</b>
                {NOMBRES[s]}
              </span>
              {bases ? (
                celda(s, 'base', 'Base')
              ) : (
                <span className="suave">{numero(p.base)}</span>
              )}
              {ataque ? <span className="suave">—</span> : celda(s, 'nivel', 'Nivel')}
              {fija(p.evo, 'Evo', 'La da la clase al evolucionar')}
              {celda(s, 'bonos', 'Bonos')}
              {fija(p.equipo, 'Equipo', 'Se cambia en Inventario')}
              {fija(p.armas, 'Armas', 'Se cambia en Inventario')}
              {celda(s, 'de20', 'De 20')}
              <span className="t-numero-fila">{numero(total(hoja, s))}</span>
            </div>
          )
        })}
        <p className="t-dato suave">
          En LCK, CHR y SAB, subir 1 cuesta 10 puntos. En las demás, cuando Nivel llega
          a 700, subir 1 cuesta 20: esos puntos van en De 20. Lo que está en gris se
          suma solo. ATK y MATK no suben con puntos de nivel. {nota}
          {fit && (
            <>
              {': '}
              <Clave nombre={fit} />.
            </>
          )}
        </p>
      </div>
      <div className="panel-puntos">
        <Peso
          lado={168}
          n={
            <span
              className="t-numero-grande"
              style={{ color: quedan < 0 ? 'var(--dano)' : undefined }}
            >
              {numero(quedan)}
            </span>
          }
        />
        <b className="t-boton">
          {quedan < 0 ? 'puntos de más, revísalos' : 'puntos de stat sin repartir'}
        </b>
        <Columna g={8} style={{ alignSelf: 'stretch' }}>
          <Dato nombre="Repartidos">
            {numero(repartidos)} de {numero(ganados)}
          </Dato>
          <Dato nombre="Puntos de fit">{todosLosLibres(hoja)}</Dato>
          <Dato nombre="DEF">{numero(DEF)}</Dato>
          <Dato nombre="MDEF">{numero(MDEF)}</Dato>
          <Dato nombre="ASPD">{numero(ASPD)}</Dato>
          <Dato nombre="Movimiento">{numero(Movimiento)}</Dato>
        </Columna>
      </div>
    </section>
  )
}
