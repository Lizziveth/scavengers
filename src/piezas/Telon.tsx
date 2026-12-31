import { useLayoutEffect, useRef, type ReactNode } from 'react'
import { Icono } from './Icono.tsx'
import './Ventana.css'
type Props = {
  titulo: string
  cierra: () => void
  /** El panel lateral se apoya a la derecha, de arriba abajo */
  lado?: boolean
  children: ReactNode
}
export function Telon({ titulo, cierra, lado, children }: Props) {
  const telon = useRef<HTMLDialogElement>(null)
  useLayoutEffect(() => {
    const este = telon.current
    este?.showModal()
    return () => este?.close()
  }, [])
  return (
    <dialog
      ref={telon}
      className={lado ? 'telon lado' : 'telon'}
      aria-label={titulo}
      onClose={() => telon.current?.open || cierra()}
      onMouseDown={(e) => e.target === telon.current && telon.current.close()}
    >
      {children}
    </dialog>
  )
}
export function Cerrar({ cierra }: { cierra: () => void }) {
  return (
    <button type="button" className="cerrar" aria-label="Cerrar" onClick={cierra}>
      <Icono nombre="cerrar" color="currentColor" />
    </button>
  )
}
