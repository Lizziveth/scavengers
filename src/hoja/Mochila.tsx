import { useState } from 'react'
import { useAcciones } from '../lib/hoja/acciones.ts'
import { ARMAS, nombreDe, SIN_COLOCAR, textoDeBonos } from '../lib/hoja/equipo.ts'
import { useGuardarHoja } from '../lib/hoja/guardar.ts'
import type { Hoja, Objeto } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Condicion } from '../piezas/Condicion.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Numero } from '../piezas/Numero.tsx'
import './Mochila.css'
const HUECOS_DE_ARMA = 8
const A_LA_VISTA = 10
function Dinero({ hoja, puede }: { hoja: Hoja; puede: boolean }) {
  const guardar = useGuardarHoja(hoja)
  const guardado = hoja.ajustes.dinero ?? 0
  const [dinero, setDinero] = useState(guardado)
  return (
    <Columna alinea="flex-start">
      <span className="t-dato suave">Dinero</span>
      {puede ? (
        <Numero
          aria-label="Dinero"
          className="dinero t-numero"
          simbolo="$"
          valor={dinero}
          cambia={setDinero}
          onBlur={() =>
            dinero !== guardado && guardar({ ajustes: { ...hoja.ajustes, dinero } })
          }
        />
      ) : (
        <span className="t-numero">${numero(guardado, 2)}</span>
      )}
    </Columna>
  )
}
type Props = {
  hoja: Hoja
  puede: boolean
  /** Sin objeto, añade uno */
  edita?: (o?: Objeto) => void
}
export function Mochila({ hoja, puede, edita }: Props) {
  const { equipa } = useAcciones(hoja)
  const [todo, setTodo] = useState(false)
  const guardados = hoja.objetos.filter((o) => !o.equipado && o.puesto !== SIN_COLOCAR)
  const armas = guardados.filter((o) => ARMAS.includes(o.puesto ?? ''))
  const cosas = guardados
    .filter((o) => !armas.includes(o))
    .sort((a, b) => b.cantidad - a.cantidad)
  const vistas = todo ? cosas : cosas.slice(0, A_LA_VISTA)
  return (
    <Columna g={48}>
      <Columna g={8}>
        <Fila reparte="space-between">
          <h2 className="t-subtitulo">Mochila</h2>
          {edita && (
            <Accion aria-label="Añadir a la mochila" onClick={() => edita()}>
              + Añadir
            </Accion>
          )}
        </Fila>
        <Dinero key={hoja.ajustes.dinero} hoja={hoja} puede={puede} />
        {cosas.length > 0 && (
          <Columna g={8} style={{ paddingTop: 8 }}>
            {vistas.map((o) => {
              const dato = (
                <Dato nombre={nombreDe(o)}>
                  <b className="t-boton">{numero(o.cantidad)}</b>
                </Dato>
              )
              return edita ? (
                <button
                  key={o.id}
                  type="button"
                  className="fila-pulsable"
                  onClick={() => edita(o)}
                >
                  {dato}
                </button>
              ) : (
                <div key={o.id}>{dato}</div>
              )
            })}
          </Columna>
        )}
        {cosas.length > A_LA_VISTA && (
          <Accion style={{ alignSelf: 'flex-start' }} onClick={() => setTodo(!todo)}>
            {todo ? 'Ver menos' : `Ver los ${cosas.length} objetos`}
          </Accion>
        )}
      </Columna>
      {armas.length > 0 && (
        <Columna g={8}>
          <Fila reparte="space-between">
            <h2 className="t-subtitulo">Armas guardadas</h2>
            <span className="t-dato suave">
              {armas.length} de {HUECOS_DE_ARMA}
            </span>
          </Fila>
          <div>
            {armas.map((o) => (
              <Condicion
                key={o.id}
                nombre={nombreDe(o)}
                texto={textoDeBonos(o, hoja.recursos.sp?.nombre)}
                encendida={false}
                cambia={puede ? () => equipa(o, o.puesto) : undefined}
              />
            ))}
          </div>
        </Columna>
      )}
    </Columna>
  )
}
