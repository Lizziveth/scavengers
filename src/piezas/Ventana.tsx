import { useEffect, useId, useRef, type ReactNode } from 'react'
import { Fila } from './Caja.tsx'
import { Esquinas } from './Esquinas.tsx'
import { Icono } from './Icono.tsx'
import './Ventana.css'
type Props = {
  titulo: string
  cierra: () => void
  ancho?: number
  className?: string
  children: ReactNode
}
export function Ventana({
  titulo,
  cierra,
  ancho = 480,
  className = '',
  children,
}: Props) {
  const id = useId()
  const telon = useRef<HTMLDialogElement>(null)
  useEffect(() => {
    telon.current?.showModal()
  }, [])
  return (
    <dialog
      ref={telon}
      className="telon"
      aria-labelledby={id}
      onClose={cierra}
      onMouseDown={(e) => e.target === telon.current && telon.current.close()}
    >
      <div className={`ventana ${className}`} style={{ width: ancho }}>
        <Esquinas />
        <Fila reparte="space-between">
          <h2 id={id} className="t-subtitulo">
            {titulo}
          </h2>
          <button
            type="button"
            className="cerrar"
            aria-label="Cerrar"
            onClick={() => telon.current?.close()}
          >
            <Icono nombre="cerrar" color="currentColor" />
          </button>
        </Fila>
        {children}
      </div>
    </dialog>
  )
}
/** l0os botones de abajo a la derecha */
export function PieDeVentana({ children }: { children: ReactNode }) {
  return (
    <Fila g={8} reparte="flex-end" style={{ paddingTop: 8 }}>
      {children}
    </Fila>
  )
}
