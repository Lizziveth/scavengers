import { Icono } from './Icono.tsx'
import './Busqueda.css'
type Props = {
  valor: string
  cambia: (texto: string) => void
  /** Buscar entre las 248 */
  texto: string
  ancho?: number
  /** La de 88, con el texto como un título y cuántos hay */
  grande?: string
}
export function Busqueda({ valor, cambia, texto, ancho = 280, grande }: Props) {
  const grandota = grande !== undefined
  return (
    <search
      className={grandota ? 'busqueda grande' : 'busqueda'}
      style={{ width: grandota ? undefined : ancho }}
    >
      <Icono nombre="lupa" />
      <input
        type="search"
        aria-label={texto}
        placeholder={texto}
        autoComplete="off"
        value={valor}
        onChange={(e) => cambia(e.target.value)}
      />
      {valor && grande && (
        <span className="suave" role="status">
          {grande}
        </span>
      )}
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
