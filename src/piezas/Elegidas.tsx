import { Columna, Fila } from './Caja.tsx'
import { Selector, type Opcion } from './Selector.tsx'
import './Filtro.css'
type Props<T extends string> = {
  etiqueta: string
  vacio: string
  opciones: readonly Opcion[]
  elegidas: readonly { clave: T; texto: string }[]
  anade: (valor: string) => void
  quita: (clave: T) => void
  error?: string
}
/** Un selector del que se pueden escoger varias. Las escogidas quedan debajo */
export function Elegidas<T extends string>(p: Props<T>) {
  return (
    <Columna g={8}>
      <Selector
        etiqueta={p.etiqueta}
        vacio={p.vacio}
        opciones={p.opciones}
        value=""
        error={p.error}
        onChange={(e) => e.target.value && p.anade(e.target.value)}
      />
      {p.elegidas.length > 0 && (
        <Fila g={8} role="group" aria-label="Elegidas" style={{ flexWrap: 'wrap' }}>
          {p.elegidas.map(({ clave, texto }) => (
            <button
              key={clave}
              type="button"
              className="filtro"
              aria-label={`Quitar ${texto}`}
              onClick={() => p.quita(clave)}
            >
              {texto} <span aria-hidden="true">×</span>
            </button>
          ))}
        </Fila>
      )}
    </Columna>
  )
}
