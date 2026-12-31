import { Fragment } from 'react'
import { Link } from 'react-router'
import { trocear } from '../lib/texto.ts'
import { ConVista } from './ConVista.tsx'
import './FilaDeFit.css'
/** Una palabra clave: lleva a su página y enseña su vista previa */
export function Clave({ nombre, children }: { nombre: string; children?: string }) {
  // Buscar va directo a la página si hay una que se llame así
  const a = `/buscar?${new URLSearchParams({ q: nombre, ve: '1' })}`
  return (
    <ConVista de={nombre}>
      <Link className="en-linea" to={a}>
        {children ?? nombre}
      </Link>
    </ConVista>
  )
}
/** Un texto con sus palabras clave y sus negritas */
export function Texto({ children }: { children: string }) {
  return trocear(children).map((x, i) => (
    <Fragment key={i}>
      {x.t === 'texto' && x.v}
      {x.t === 'fuerte' && <b className="t-boton">{x.v}</b>}
      {x.t === 'clave' && <Clave nombre={x.nombre}>{x.v}</Clave>}
    </Fragment>
  ))
}
