import { CAMBIOS, type TipoDeCambio } from '../lib/cronica/tipos.ts'
import { Signo } from '../cronica/Cambio.tsx'
import { Icono } from '../piezas/Icono.tsx'
import './BloqueEditable.css'
type Cambio = { tipo: TipoDeCambio; texto: string }
type Props = Cambio & { cambia: (c: Cambio) => void; quita: () => void }
/** Un cambio mientras se escribe: qué clase de cambio es, el texto y quitarlo */
export function BloqueEditable({ tipo, texto, cambia, quita }: Props) {
  return (
    <div className="bloque-editable">
      <div className="tipo-de-cambio">
        <span aria-hidden="true">
          <Signo tipo={tipo} />
        </span>
        <select
          className="hueco"
          aria-label="Clase de cambio"
          value={tipo}
          onChange={(e) => cambia({ tipo: e.target.value as TipoDeCambio, texto })}
        >
          {Object.entries(CAMBIOS).map(([valor, [nombre]]) => (
            <option key={valor} value={valor}>
              {nombre}
            </option>
          ))}
        </select>
      </div>
      <textarea
        className="hueco"
        aria-label="Texto del cambio"
        placeholder="[texto del cambio]"
        rows={1}
        value={texto}
        onChange={(e) => cambia({ tipo, texto: e.target.value })}
      />
      <button
        type="button"
        className="quita-cambio"
        aria-label="Quitar este cambio"
        onClick={quita}
      >
        <Icono nombre="cerrar" color="currentColor" />
      </button>
    </div>
  )
}
