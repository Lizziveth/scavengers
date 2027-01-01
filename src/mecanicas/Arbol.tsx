import { Link } from 'react-router'
import {
  caminoDe,
  NIVELES,
  type Arbol as Datos,
  type Nodo,
  type Rama,
} from '../lib/mecanicas/arbol.ts'
import { ConVista } from '../piezas/ConVista.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './Arbol.css'
/** Dónde empieza cada columna, de 1016. La última es la de Godlike */
const X = [0, 232, 488, 744, 1016]
const ALTO = 56
const BRAZO = 12
const parte = (n: number) => `${(n / 1016) * 100}%`
function NombreDeNodo({ rama, elegida }: { rama: Rama; elegida: boolean }) {
  if (!rama.nombre) {
    return (
      <span className="nodo oculta" title="Una evolución secreta">
        <Rombo color="var(--debuff)" />
        ???
      </span>
    )
  }
  return (
    <ConVista de={rama.nombre}>
      <Link
        to={`?elegida=${rama.slug}`}
        replace
        preventScrollReset
        className={rama.oculta ? 'nodo oculta' : 'nodo'}
        aria-label={`${rama.nombre}, nivel ${rama.nivel}`}
        aria-current={elegida ? 'true' : undefined}
      >
        <Rombo color="currentColor" />
        <span>{rama.nombre}</span>
        <span className="su-nivel">, nivel {rama.nivel}</span>
      </Link>
    </ConVista>
  )
}
type PropsNodo = { nodo: Nodo; encendido: boolean; elegida: boolean }
function UnNodo({ nodo: n, encendido, elegida }: PropsNodo) {
  const largo = X[n.hasta ?? n.columna + 1] - X[n.columna]
  const falta = n.bifurca ? BRAZO : 0
  return (
    <li
      className={encendido ? 'encendido' : undefined}
      style={{
        top: n.fila * ALTO,
        left: parte(X[n.columna]),
        width: `calc(${parte(largo)} - ${falta}px)`,
        ['--nivel' as string]: n.columna,
      }}
    >
      <NombreDeNodo rama={n.rama} elegida={elegida} />
      {n.hasta !== null && <i className="conector" />}
    </li>
  )
}
type Props = {
  arbol: Datos
  elegida?: Rama
  piden: Record<string, string[]>
  /** Las de los jugadores tienen sus propios niveles: se ven en cada una */
  suyos?: boolean
}
export function Arbol({ arbol, elegida, piden, suyos }: Props) {
  const camino = caminoDe(elegida, arbol)
  const ultima = Math.max(...arbol.nodos.map((n) => n.columna))
  const columnas = suyos ? NIVELES.slice(0, ultima + 1) : NIVELES
  const encendidos = arbol.nodos.flatMap((n) =>
    n.bifurca && camino.has(n.rama.id)
      ? n.hijas
          .filter((h) => camino.has(h.rama.id))
          .map((h) => ({
            columna: h.columna,
            de: Math.min(n.fila, h.fila),
            a: Math.max(n.fila, h.fila),
          }))
      : [],
  )
  const tronco = (clase: string) => (t: Datos['troncos'][number]) => (
    <i
      key={`${clase}-${t.columna}-${t.de}-${t.a}`}
      className={clase}
      style={{
        top: (t.de + 0.5) * ALTO,
        left: `calc(${parte(X[t.columna])} - ${BRAZO}px)`,
        height: (t.a - t.de) * ALTO,
      }}
    />
  )
  return (
    <div className={suyos ? 'arbol con-niveles' : 'arbol'}>
      <div className="columnas-del-arbol">
        {columnas.map((nivel, i) => (
          <div key={nivel} style={{ width: parte(X[i + 1] - X[i]) }}>
            <span className="t-subtitulo laton">
              {suyos ? `${i + 1}.ª evolución` : `Nivel ${nivel}`}
            </span>
            {!suyos && <span className="t-dato suave">{piden[nivel]?.join(', ')}</span>}
          </div>
        ))}
      </div>
      <div className="lineas" style={{ height: arbol.filas * ALTO }}>
        {arbol.troncos.map(tronco('tronco'))}
        {encendidos.map(tronco('tronco encendido'))}
        {arbol.nodos.map(
          (n) =>
            n.desde !== null && (
              <i
                key={n.rama.id}
                className={camino.has(n.rama.id) ? 'brazo encendido' : 'brazo'}
                style={{
                  top: (n.fila + 0.5) * ALTO,
                  left: `calc(${parte(X[n.desde])} - ${BRAZO}px)`,
                  width: `calc(${parte(X[n.columna] - X[n.desde])} + ${BRAZO}px)`,
                }}
              />
            ),
        )}
        <ul>
          {arbol.nodos.map((n) => (
            <UnNodo
              key={n.rama.id}
              nodo={n}
              encendido={camino.has(n.rama.id)}
              elegida={n.rama.id === elegida?.id}
            />
          ))}
        </ul>
      </div>
    </div>
  )
}
type PropsGodlike = { rama: Rama; ramas: number }
/** La última evolución: una columna a la derecha, donde acaban todas las ramas */
export function ColumnaGodlike({ rama, ramas }: PropsGodlike) {
  const dentro = (
    <>
      <span className="t-titulo-medio">{rama.nombre ?? '???'}</span>
      <span>Godlike</span>
      <span className="t-dato">
        {ramas === 1 ? '1 rama llega hasta aquí' : `${ramas} ramas llegan hasta aquí`}
      </span>
    </>
  )
  const clase = 'columna-godlike f-godlike'
  return rama.slug ? (
    <Link to={`/mecanicas/clases/${rama.slug}`} className={clase}>
      {dentro}
    </Link>
  ) : (
    <div className={clase}>{dentro}</div>
  )
}
