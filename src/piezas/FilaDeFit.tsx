import type { ReactNode } from 'react'
import { Link } from 'react-router'
import { Columna } from './Caja.tsx'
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
  peso?: ReactNode
  /** Adónde lleva el nombre, o qué hace al pulsarlo */
  a?: string
  alPulsar?: () => void
}
export function FilaDeFit({ nombre, efecto, etiqueta, peso, a, alPulsar }: Props) {
  return (
    <div className="fila-fit">
      {peso !== undefined && <Peso n={peso} />}
      <div className="texto">
        {alPulsar && (
          <button type="button" className="clave" onClick={alPulsar}>
            {nombre}
          </button>
        )}
        {a && !alPulsar && (
          <Link to={a} className="clave">
            {nombre}
          </Link>
        )}
        {!a && !alPulsar && <span className="t-boton">{nombre}</span>}
        <p className="suave">{efecto}</p>
      </div>
      {etiqueta && <Badge>{etiqueta}</Badge>}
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
