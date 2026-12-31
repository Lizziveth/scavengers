import { useState, type ReactNode } from 'react'
import { Icono } from './Icono.tsx'
import './Grupo.css'
type Props = {
  titulo: string
  nota?: string
  recuento: string
  abierto?: boolean
  /** El tamaño fino, para listas dentro de una caja */
  fino?: boolean
  children: ReactNode
}
export function Grupo({
  titulo,
  nota,
  recuento,
  abierto = false,
  fino,
  children,
}: Props) {
  const [visto, setVisto] = useState(abierto)
  return (
    <details
      className={fino ? 'grupo fino' : 'grupo'}
      open={abierto}
      onToggle={(e) => e.currentTarget.open && setVisto(true)}
    >
      <summary>
        <span className="abierto">
          <Icono nombre="abajo" />
        </span>
        <span className="cerrado">
          <Icono nombre="derecha" />
        </span>
        {fino ? (
          <span className="t-boton">{titulo}</span>
        ) : (
          <h2 className="t-titulo-medio">{titulo}</h2>
        )}
        {nota && <span className="t-dato suave">{nota}</span>}
        <i />
        <span className="t-dato">{recuento}</span>
      </summary>
      {visto && children}
    </details>
  )
}
