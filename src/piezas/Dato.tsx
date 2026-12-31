import type { ReactNode } from 'react'
import './Dato.css'
type Props = { nombre: string; children: ReactNode; largo?: boolean }
export function Dato({ nombre, children, largo }: Props) {
  if (largo) {
    return (
      <div className="dato largo">
        <div className="suave">{nombre}</div>
        <div>{children}</div>
      </div>
    )
  }
  return (
    <div className="dato">
      <span className="suave">{nombre}</span>
      <i />
      <span>{children}</span>
    </div>
  )
}
