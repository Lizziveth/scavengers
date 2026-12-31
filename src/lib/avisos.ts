import { createContext, useContext } from 'react'
export type Aviso = {
  tipo: 'bien' | 'mal'
  texto: string
  /** Un aviso nuevo con la misma clave quita al de antes */
  clave?: string
  /** Un enlace rosa al final*/
  accion?: string
  alPulsar?: () => void
}
export const ContextoDeAvisos = createContext<(aviso: Aviso) => void>(() => {})
/** const avisar = useAvisar(); avisar({ tipo: 'bien', texto: 'Guardado' }) */
export function useAvisar() {
  return useContext(ContextoDeAvisos)
}
