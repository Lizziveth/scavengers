import type { ReactNode } from 'react'
import { numero, porcentaje } from '../../lib/numeros.ts'
import './Calculadora.css'
type PropsPaso = {
  titulo: string
  detalle: ReactNode
  cambio?: string
  /** Cuánto había y cuánto queda */
  antes: number
  queda: number
  /** Lo que llena la barra entera */
  tope: number
  /** En un golpe, la barra es Vida que se pierde */
  baja?: boolean
}
export function Paso({ titulo, detalle, cambio, ...p }: PropsPaso) {
  const [menos, mas] = [Math.min(p.antes, p.queda), Math.max(p.antes, p.queda)]
  const ancho = (n: number) => `${porcentaje(n, p.tope)}%`
  const quita = p.queda < p.antes
  return (
    <li className="paso">
      <div className="texto">
        <b className="t-boton">{titulo}</b>
        <span className="t-dato suave">{detalle}</span>
      </div>
      <div className="tramo" aria-hidden="true">
        <i className={p.baja ? 'vida' : ''} style={{ width: ancho(menos) }} />
        <i className={quita ? 'quita' : 'suma'} style={{ width: ancho(mas - menos) }} />
      </div>
      <span className="t-dato-fuerte">{cambio}</span>
      <span className="t-numero-fila">{numero(p.queda)}</span>
    </li>
  )
}
type PropsRombo = { arriba: string; n: number | null; abajo: string }
export function RomboDeResultado({ arriba, n, abajo }: PropsRombo) {
  const texto = n === null ? '—' : numero(n)
  // Con más de siete cifras el número se encoge para no salirse
  const letra = Math.min(72, Math.floor(620 / texto.length))
  return (
    <div className="rombo-de-resultado">
      <i className="f-dado" />
      <output>
        <span className="suave">{arriba}</span>
        <span className="t-numero-pieza" style={{ fontSize: letra }}>
          {texto}
        </span>
        <b className="t-boton">{abajo}</b>
      </output>
    </div>
  )
}
