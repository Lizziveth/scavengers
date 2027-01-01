import type { ReactNode } from 'react'
import { Link } from 'react-router'
import { Columna } from './Caja.tsx'
import { ConVista } from './ConVista.tsx'
import { Accion } from './Enlace.tsx'
import { Badge } from './Etiqueta.tsx'
import { Rombo } from './Rombo.tsx'
import './FilaDeFit.css'
/** El rombo con el número de puntos que pesa */
export function Peso({ n, lado = 44 }: { n: ReactNode; lado?: number }) {
  return (
    <span style={{ position: 'relative', flex: 'none', width: lado, height: lado }}>
      <Rombo lado={lado} color="var(--fondo-liso)" borde="var(--laton)" />
      <b
        className="t-dato-fuerte"
        style={{
          position: 'absolute',
          inset: 0,
          display: 'grid',
          placeItems: 'center',
        }}
      >
        {n}
      </b>
    </span>
  )
}
type Props = {
  nombre: string
  efecto: string
  etiqueta?: string | null
  /** Un set sin completar: todavía no cuenta */
  apagada?: boolean
  peso?: ReactNode
  /** Adónde lleva el nombre, o qué hace al pulsarlo */
  a?: string
  alPulsar?: () => void
  /** Es el que se buscaba: se marca y la página baja hasta él */
  marcado?: boolean
}
function alLlegar(fila: HTMLElement | null) {
  fila?.scrollIntoView({ block: 'center' })
}
export function FilaDeFit(p: Props) {
  const { nombre, efecto, etiqueta, apagada, peso, a, alPulsar, marcado } = p
  return (
    <div
      className={marcado ? 'fila-fit marcado' : 'fila-fit'}
      ref={marcado ? alLlegar : undefined}
    >
      {peso !== undefined && <Peso n={peso} />}
      <div className="texto">
        {alPulsar && (
          <button type="button" className="clave" onClick={alPulsar}>
            {nombre}
          </button>
        )}
        {a && !alPulsar && (
          <ConVista de={nombre}>
            <Link to={a} className="clave">
              {nombre}
            </Link>
          </ConVista>
        )}
        {!a && !alPulsar && <span className="t-boton">{nombre}</span>}
        <p className="suave">{efecto}</p>
      </div>
      {etiqueta && (
        <Badge tono={apagada === false ? 'laton' : 'neutro'}>{etiqueta}</Badge>
      )}
    </div>
  )
}
export function FitLibre({ texto, elige }: { texto: string; elige?: () => void }) {
  return (
    <div className="fit-libre">
      <Columna g={4} llena>
        <span className="t-boton">Fit libre</span>
        <span className="t-dato suave">{texto}</span>
      </Columna>
      {elige && <Accion onClick={elige}>+ Elegir fit</Accion>}
    </div>
  )
}
