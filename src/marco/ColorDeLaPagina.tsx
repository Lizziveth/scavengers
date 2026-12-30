import { useTema } from '../lib/tema.ts'
import type { Tema } from '../lib/tipos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Esquinas } from '../piezas/Esquinas.tsx'
import { Icono } from '../piezas/Icono.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import '../piezas/Ventana.css'
import './ColorDeLaPagina.css'
/** El color de cada tema. Van escritos porque se ven los seis a la vez */
const OPCIONES: [Tema, string, string][] = [
  ['morado', 'Morado', '#e4689f'],
  ['verde', 'Verde', '#5fbf8f'],
  ['rojo', 'Rojo', '#f07a6a'],
  ['azul', 'Azul', '#7fa6f0'],
  ['ambar', 'Ámbar', '#e0a24a'],
  ['negro', 'Negro', '#e9e2d8'],
]
export function ColorDeLaPagina() {
  const { tema, elige } = useTema()
  return (
    <>
      <button
        type="button"
        className="abre-color"
        aria-label="Color de la página"
        popoverTarget="panel-color"
      >
        <Rombo lado={16} color="var(--runa)" />
      </button>
      <div id="panel-color" popover="auto" className="ventana panel-color">
        <Esquinas />
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">Color de la página</h2>
          <button
            type="button"
            className="cerrar"
            aria-label="Cerrar"
            popoverTarget="panel-color"
          >
            <Icono nombre="cerrar" color="currentColor" />
          </button>
        </Fila>
        <p className="suave">
          Cambia el acento y los fondos de toda la web. Solo lo ves tú.
        </p>
        <div className="colores">
          {OPCIONES.map(([id, nombre, color]) => (
            <button
              key={id}
              type="button"
              className="color"
              aria-pressed={id === tema}
              onClick={() => elige(id)}
            >
              <Rombo lado={40} color={color} />
              <Columna llena>
                <span className="t-boton">{nombre}</span>
                {id === tema && <span className="t-dato">En uso</span>}
              </Columna>
              {id === tema && <Rombo color="var(--texto)" />}
            </button>
          ))}
        </div>
      </div>
    </>
  )
}
