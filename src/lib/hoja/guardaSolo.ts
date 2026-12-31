import { useEffect, useRef, useState } from 'react'
export type EstadoDeGuardado = '' | 'pendiente' | 'guardada' | 'mal'
/** Guarda lo último que se le da cuando pasa un rato sin cambios */
export function useGuardaSolo<T extends object>(
  guarda: (cambios: T) => Promise<boolean>,
  espera = 800,
) {
  const [estado, setEstado] = useState<EstadoDeGuardado>('')
  const pendiente = useRef<T | null>(null)
  const reloj = useRef(0)
  const manda = useRef(guarda)
  useEffect(() => {
    manda.current = guarda
  })
  async function ya() {
    clearTimeout(reloj.current)
    const cambios = pendiente.current
    if (!cambios) return
    pendiente.current = null
    const bien = await manda.current(cambios)
    // Si falla, vuelve a quedar pendiente, sin pisar lo que se haya escrito después
    if (!bien) pendiente.current = { ...cambios, ...(pendiente.current ?? {}) }
    setEstado(bien ? (pendiente.current ? 'pendiente' : 'guardada') : 'mal')
  }
  const cierra = useRef(ya)
  useEffect(() => {
    cierra.current = ya
  })
  // Al cambiar de nota, de página o de pestaña, guarda sin esperar
  useEffect(() => {
    const alIrse = () => document.hidden && cierra.current()
    document.addEventListener('visibilitychange', alIrse)
    return () => {
      document.removeEventListener('visibilitychange', alIrse)
      cierra.current()
    }
  }, [])
  function apunta(cambios: T) {
    pendiente.current = { ...pendiente.current, ...cambios }
    setEstado('pendiente')
    clearTimeout(reloj.current)
    reloj.current = window.setTimeout(ya, espera)
  }
  return { estado, apunta, reintenta: ya }
}
