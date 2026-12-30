import type { ComponentProps } from 'react'
import { clasesDeBoton, type Aspecto } from '../lib/clasesDeBoton.ts'
import './Boton.css'
type Props = ComponentProps<'button'> &
  Aspecto & {
    /** Texto mientras se guarda. Si está, el botón se apaga */
    cargando?: string | false
  }
export function Boton({ tipo, bajo, ancho, cargando, children, ...resto }: Props) {
  return (
    <button
      type="button"
      {...resto}
      className={clasesDeBoton({ tipo, bajo, ancho }, resto.className)}
      disabled={resto.disabled || !!cargando}
    >
      {cargando || children}
    </button>
  )
}
