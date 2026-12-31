import { useId, useState } from 'react'
import './Campo.css'
import './Dato.css'
type Props = {
  nombre: string
  valor: string
  cambia: (valor: string) => void
  /** Si las hay, se elige de una lista */
  opciones?: readonly string[]
}
const OTRO = 'Escribir otro…'
export function DatoEditable({ nombre, valor, cambia, opciones }: Props) {
  const id = useId()
  const [libre, setLibre] = useState(false)
  const lista = opciones && !libre
  const todas =
    lista && valor && !opciones.includes(valor) ? [valor, ...opciones] : opciones
  return (
    <div className="dato editable">
      <label htmlFor={id} className="suave">
        {nombre}
      </label>
      {lista ? (
        <select
          id={id}
          className="hueco"
          value={valor}
          onChange={(e) => {
            if (e.target.value === OTRO) setLibre(true)
            else cambia(e.target.value)
          }}
        >
          <option value="">[{nombre.toLowerCase()}]</option>
          {todas?.map((o) => (
            <option key={o}>{o}</option>
          ))}
          <option>{OTRO}</option>
        </select>
      ) : (
        <input
          id={id}
          className="hueco"
          value={valor}
          placeholder={`[${nombre.toLowerCase()}]`}
          onChange={(e) => cambia(e.target.value)}
        />
      )}
    </div>
  )
}
const MESES =
  'enero,febrero,marzo,abril,mayo,junio,' +
  'julio,agosto,septiembre,octubre,noviembre,diciembre'
const DIAS = Array.from({ length: 31 }, (_, i) => String(i + 1))
/** Día y mes. Se guarda como se lee: 4 de mayo */
export function DatoFecha({ nombre, valor, cambia }: Omit<Props, 'opciones'>) {
  const [dia = '', mes = ''] = valor.split(' de ')
  const une = (d: string, m: string) => cambia(d || m ? `${d} de ${m}` : '')
  return (
    <fieldset className="dato editable">
      <legend className="solo-lector">{nombre}</legend>
      <span className="suave" aria-hidden="true">
        {nombre}
      </span>
      <span className="fecha">
        <select
          className="hueco"
          aria-label="Día"
          value={dia}
          onChange={(e) => une(e.target.value, mes)}
        >
          <option value="">[día]</option>
          {DIAS.map((d) => (
            <option key={d}>{d}</option>
          ))}
        </select>
        <select
          className="hueco"
          aria-label="Mes"
          value={mes}
          onChange={(e) => une(dia, e.target.value)}
        >
          <option value="">[mes]</option>
          {MESES.split(',').map((m) => (
            <option key={m}>{m}</option>
          ))}
        </select>
      </span>
    </fieldset>
  )
}
