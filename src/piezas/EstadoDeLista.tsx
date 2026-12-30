import type { ReactNode } from 'react'
import { Boton } from './Boton.tsx'
import { Columna } from './Caja.tsx'
import './Avisos.css'
const HUECOS = [{ width: 88 }, { width: 160 }, { flex: 1 }, { width: 72 }]
export function Cargando({ filas = 4 }: { filas?: number }) {
  return (
    <div role="status" aria-label="Cargando">
      {Array.from({ length: filas }, (_, f) => (
        <div key={f} className="fila-cargando">
          {HUECOS.map((ancho, h) => (
            <i key={h} style={ancho} />
          ))}
        </div>
      ))}
    </div>
  )
}
/** que: "los estados", "tus personajes"… */
export function NoCarga({ que, reintenta }: { que: string; reintenta: () => void }) {
  return (
    <div className="no-carga mal" role="alert">
      <span className="signo">!</span>
      <Columna llena>
        <b className="t-boton">No se han podido cargar {que}</b>
        <span className="suave">Comprueba la conexión y vuelve a intentarlo.</span>
      </Columna>
      <Boton onClick={reintenta}>Reintentar</Boton>
    </div>
  )
}
export function Vacio({ children }: { children: ReactNode }) {
  return <p className="suave">{children}</p>
}
