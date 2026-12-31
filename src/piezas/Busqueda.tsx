import { Icono } from './Icono.tsx'
import './Busqueda.css'
type Props = {
  valor: string
  cambia: (texto: string) => void
  /** Buscar entre las 248 */
  texto: string
  ancho?: number
}
export function Busqueda({ valor, cambia, texto, ancho = 280 }: Props) {
  return (
    <search className="busqueda" style={{ width: ancho }}>
      <Icono nombre="lupa" />
      <input
        type="search"
        aria-label={texto}
        placeholder={texto}
        autoComplete="off"
        value={valor}
        onChange={(e) => cambia(e.target.value)}
      />
      {valor && (
        <button
          type="button"
          aria-label="Borrar la búsqueda"
          onClick={() => cambia('')}
        >
          <Icono nombre="cerrar" color="var(--texto-suave)" />
        </button>
      )}
    </search>
  )
}
