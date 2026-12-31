import { useEffect, useLayoutEffect, useRef, useState, type ReactNode } from 'react'
import { createPortal } from 'react-dom'
import { useEntrada } from '../lib/mecanicas/pedir.ts'
import { VistaPrevia } from './VistaPrevia.tsx'
const ANCHO = 336
/** Lo que se espera antes de abrir y de cerrar, en milésimas */
const [ABRE, CIERRA] = [250, 150]
/** Lo que haya dentro abre la vista previa de ese nombre */
export function ConVista({ de, children }: { de: string; children: ReactNode }) {
  const [abierta, setAbierta] = useState(false)
  const reloj = useRef(0)
  const caja = useRef<HTMLSpanElement>(null)
  useEffect(() => () => clearTimeout(reloj.current), [])
  function pronto(abre: boolean, espera: number) {
    clearTimeout(reloj.current)
    reloj.current = window.setTimeout(() => setAbierta(abre), espera)
  }
  return (
    <span
      ref={caja}
      onPointerEnter={(e) => e.pointerType === 'mouse' && pronto(true, ABRE)}
      onPointerLeave={() => pronto(false, CIERRA)}
      onFocus={(e) => e.target.matches(':focus-visible') && pronto(true, 0)}
      onBlur={(e) => !e.relatedTarget?.closest('.flotante') && pronto(false, 0)}
      onClick={() => pronto(false, 0)}
    >
      {children}
      {abierta && <Flotante de={de} junto={caja} cierra={() => setAbierta(false)} />}
    </span>
  )
}
type Props = {
  de: string
  junto: { current: HTMLElement | null }
  cierra: () => void
}
function Flotante({ de, junto, cierra }: Props) {
  const { data } = useEntrada(de)
  const caja = useRef<HTMLDivElement>(null)
  const entrada = data?.[0]
  // Escape la cierra aunque el foco esté en otro sitio
  useEffect(() => {
    const mira = (e: KeyboardEvent) => e.key === 'Escape' && cierra()
    document.addEventListener('keydown', mira)
    return () => document.removeEventListener('keydown', mira)
  }, [cierra])
  // Debajo de la palabra. Si no cabe, encima; y nunca fuera de la pantalla
  useLayoutEffect(() => {
    const [este, palabra] = [caja.current, junto.current]
    if (!este || !palabra) return
    este.showPopover()
    const sitio = palabra.getClientRects()[0]
    const alto = este.offsetHeight
    const cabe = sitio.bottom + alto < window.innerHeight
    este.style.top = `${cabe ? sitio.bottom : Math.max(0, sitio.top - alto)}px`
    const tope = Math.max(0, window.innerWidth - ANCHO)
    este.style.left = `${Math.max(0, Math.min(sitio.left, tope))}px`
  }, [entrada, junto])
  if (!data) return null
  return createPortal(
    <div ref={caja} popover="manual" className="flotante">
      {entrada ? (
        <VistaPrevia entrada={entrada} />
      ) : (
        <div className="vista-previa">
          <p className="cuerpo suave">“{de}” todavía no tiene página.</p>
        </div>
      )}
    </div>,
    document.body,
  )
}
