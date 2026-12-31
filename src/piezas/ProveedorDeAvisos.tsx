import { useCallback, useState, type ReactNode } from 'react'
import { ContextoDeAvisos, type Aviso } from '../lib/avisos.ts'
import { Accion } from './Enlace.tsx'
import './Avisos.css'
type ConNumero = Aviso & { n: number }
let siguiente = 0
export function ProveedorDeAvisos({ children }: { children: ReactNode }) {
  const [avisos, setAvisos] = useState<ConNumero[]>([])
  const quitar = useCallback((n: number) => {
    setAvisos((lista) => lista.filter((a) => a.n !== n))
  }, [])
  const avisar = useCallback(
    (aviso: Aviso) => {
      const n = siguiente++
      setAvisos((lista) => {
        const quedan = lista.filter((a) => !aviso.clave || a.clave !== aviso.clave)
        return [...quedan.slice(-2), { ...aviso, n }]
      })
      setTimeout(() => quitar(n), aviso.tipo === 'mal' ? 12000 : 6000)
    },
    [quitar],
  )
  return (
    <ContextoDeAvisos value={avisar}>
      {children}
      <div className="avisos" aria-live="polite">
        {avisos.map((a) => (
          <div key={a.n} className={`aviso ${a.tipo}`}>
            <span className="signo">{a.tipo === 'bien' ? '+' : '!'}</span>
            <span>{a.texto}</span>
            {a.accion && (
              <Accion
                onClick={() => {
                  quitar(a.n)
                  a.alPulsar?.()
                }}
              >
                {a.accion}
              </Accion>
            )}
          </div>
        ))}
      </div>
    </ContextoDeAvisos>
  )
}
