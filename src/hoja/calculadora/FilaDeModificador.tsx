import { activo, disponible } from '../../lib/calculadora/combate.ts'
import { resumenDe, textoDe } from '../../lib/calculadora/describir.ts'
import type { Modificador } from '../../lib/calculadora/tipos.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { Condicion } from '../../piezas/Condicion.tsx'
import { Contador } from '../../piezas/Contador.tsx'
import '../../piezas/Campo.css'
type Props = {
  c: Calculadora
  m: Modificador
  abre?: () => void
  /** En el panel se lee todo lo que hace, no solo lo de esta ronda */
  entero?: boolean
}
export function FilaDeModificador({ c, m, abre, entero }: Props) {
  const { combate, hoja, cambia } = c
  const objeto = hoja.objetos.find((o) => o.id === m.objeto_id)
  const falta = !disponible(m, hoja)
  const texto = entero
    ? resumenDe(m, combate.valores)
    : textoDe(m, combate.activos, combate.valores)
  return (
    <Condicion
      nombre={m.nombre}
      texto={falta ? `${texto}. Necesita ${objeto?.nombre ?? 'su objeto'}` : texto}
      encendida={activo(m) && !falta}
      propia={m.propio}
      // Lo que hace una habilidad se cambia en Mecánicas
      abre={m.habilidad_id ? undefined : abre}
      cambia={(encendido) => cambia(m, { encendido })}
      apagado={falta}
    >
      {m.control === 'contador' && (
        <Contador
          nombre={m.nombre}
          valor={m.valor}
          max={99}
          cambia={(valor) => cambia(m, { valor })}
        />
      )}
      {m.control === 'opciones' && (
        <select
          className="hueco"
          aria-label={m.nombre}
          value={m.valor}
          onChange={(e) => cambia(m, { valor: Number(e.target.value) })}
        >
          {m.opciones.map((nombre, i) => (
            <option key={nombre} value={i}>
              {nombre}
            </option>
          ))}
        </select>
      )}
      {m.control === 'automatica' && (
        <span className="t-dato suave">Según la ronda</span>
      )}
    </Condicion>
  )
}
