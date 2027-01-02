import { Link, useLocation } from 'react-router'
import { useConjuntos } from '../../lib/hoja/conjuntos.ts'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
const OTRO = '+'
type Props = {
  /** El que tiene ahora en Mecánicas */
  guardado: string
  set: string
  nuevo: boolean
  cambia: (set: string, nuevo: boolean) => void
  falta: boolean
}
/** De qué set es un objeto. Solo lo cambia el GM */
export function SuSet({ guardado, set, nuevo, cambia, falta }: Props) {
  const { data: sets = [] } = useConjuntos()
  const { pathname } = useLocation()
  const suyo = sets.find((c) => c.nombre === guardado)
  return (
    <Columna g={8}>
      <Selector
        etiqueta="Set"
        vacio="No es de ningún set"
        opciones={[
          ...sets.map((c) => c.nombre).sort((a, b) => a.localeCompare(b)),
          [OTRO, '+ Set nuevo'],
        ]}
        value={nuevo ? OTRO : set}
        onChange={({ target }) =>
          target.value === OTRO ? cambia('', true) : cambia(target.value, false)
        }
      />
      {nuevo && (
        <CampoTexto
          etiqueta="Nombre del set"
          value={set}
          error={falta && !set.trim() ? 'Falta el nombre del set' : undefined}
          onChange={(e) => cambia(e.target.value, true)}
        />
      )}
      {set !== guardado && (
        <p className="t-dato suave">
          Vale para todos los que tengan este objeto.
          {nuevo && ' Lo que da el set se pone después, abriendo aquí la pieza.'}
        </p>
      )}
      {suyo && set === guardado && (
        <Link
          className="accion"
          style={{ alignSelf: 'flex-start' }}
          to={`/panel/mecanicas?editar=conjuntos-${suyo.id}`}
          state={{ desde: pathname }}
        >
          Editar este set
        </Link>
      )}
    </Columna>
  )
}
