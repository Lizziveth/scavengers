import type { ReactNode } from 'react'
import { TIPOS, type TipoDeHabilidad } from '../lib/tipos.ts'
import { Gema } from './Rombo.tsx'
import './Etiqueta.css'
type Tono = 'neutro' | 'laton' | 'acento' | 'godlike'
export function Badge({
  tono = 'neutro',
  children,
}: {
  tono?: Tono
  children: ReactNode
}) {
  return <span className={`etiqueta ${tono}`}>{children}</span>
}
/**gema y sus nombres */
export function Chip({ tipo, texto }: { tipo: TipoDeHabilidad; texto?: string }) {
  return (
    <span className="chip">
      <Gema tipo={tipo} />
      {texto ?? TIPOS[tipo]}
    </span>
  )
}
/** bono */
export function Bono({ nombre, valor }: { nombre: string; valor: string }) {
  const tono =
    nombre === 'HP' ? 'vida' : ['SP', 'NE', 'EN'].includes(nombre) ? 'sp' : ''
  return (
    <span className={`etiqueta ${tono}`}>
      <span className={tono ? '' : 'suave'}>{nombre}</span>
      <b className="t-dato-fuerte">{valor}</b>
    </span>
  )
}
