import type { ReactNode } from 'react'
import { Rombo } from './Rombo.tsx'
import './Dato.css'
type Props = {
  nombre: string
  children: ReactNode
  largo?: boolean
  /** Está contando ahora: lleva un rombo y va en negrita */
  cuenta?: boolean
}
export function Dato({ nombre, children, largo, cuenta }: Props) {
  if (largo) {
    return (
      <div className="dato largo">
        <div className="suave">{nombre}</div>
        <div>{children}</div>
      </div>
    )
  }
  return (
    <div className={cuenta ? 'dato cuenta' : 'dato'}>
      {cuenta && <Rombo color="var(--runa)" />}
      <span className="suave">{nombre}</span>
      <i />
      <span>{children}</span>
    </div>
  )
}
