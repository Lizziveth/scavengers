import {
  cambiado,
  conAmbito,
  conDano,
  EN_BLANCO,
  faltaElegir,
  unidades,
  type Formulario,
} from '../../lib/calculadora/formulario.ts'
import { DANOS, PASOS, type Paso } from '../../lib/calculadora/tipos.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import { useTipos } from '../../lib/calculadora/nuevosTipos.ts'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { EnQueHabilidades } from '../../piezas/EnQueHabilidades.tsx'
import { QueCambia } from '../../piezas/QueCambia.tsx'
import { Selector } from '../../piezas/Selector.tsx'
type Props = {
  efectos: Formulario[]
  cambia: (efectos: Formulario[]) => void
  /** Ya se ha intentado guardar: se marca lo que falta */
  falta: boolean
  /** Las habilidades pueden cambiar con la primera evolución de su clase */
  evoluciona?: boolean
}
const CUANDO = [
  ['', 'Siempre'],
  ['base', 'Antes de la primera evolución'],
  ['evolucion', 'Desde la primera evolución'],
  ['ronda', 'Por cada ronda encendida'],
  ['carga', 'Por cada carga'],
] as const
/** Lo que cambia un fit en la calculadora de quien lo tiene */
export function Efectos({ efectos, cambia, falta, evoluciona }: Props) {
  useTipos()
  const { data: origenes = [] } = useClasesYRazas()
  const listas = { grupo: [...new Set(origenes.map((o) => o.nombre))].sort() }
  const pon = (cual: number, cambios: Partial<Formulario>) =>
    cambia(efectos.map((f, i) => (i === cual ? cambiado(f, cambios) : f)))
  return (
    <Columna g={16}>
      {efectos.map((f, i) => {
        return (
          <Columna key={i} g={8} className="hundida">
            <QueCambia que={f.que} cambia={(que) => pon(i, { que })} />
            <div className="mitades">
              <CampoTexto
                etiqueta="Cuánto"
                value={f.cuanto}
                placeholder="+15"
                error={falta && !f.cuanto.trim() ? 'Falta' : undefined}
                onChange={(e) => pon(i, { cuanto: e.target.value })}
              />
              <Selector
                etiqueta="En"
                opciones={unidades(f.que)}
                value={f.unidad}
                onChange={(e) =>
                  pon(i, { unidad: e.target.value as Formulario['unidad'] })
                }
              />
            </div>
            {conAmbito(f.que) && (
              <EnQueHabilidades
                f={f}
                cambia={(cambios) => pon(i, cambios)}
                listas={listas}
                error={falta && faltaElegir(f) ? 'Falta elegir' : undefined}
              />
            )}
            {f.que === 'dano' && f.unidad === '%' && (
              <Selector
                etiqueta="Paso de la cuenta"
                opciones={Object.entries(PASOS)}
                value={f.paso}
                onChange={(e) => pon(i, { paso: e.target.value as Paso })}
              />
            )}
            {conDano(f.que) && (
              <Selector
                etiqueta="De qué daño"
                opciones={Object.entries(DANOS)}
                value={f.de}
                onChange={(e) => pon(i, { de: e.target.value })}
              />
            )}
            {evoluciona && (
              <Selector
                etiqueta="Cuándo"
                opciones={CUANDO}
                value={f.cuando}
                onChange={(e) => pon(i, { cuando: e.target.value })}
              />
            )}
            <Accion
              style={{ alignSelf: 'flex-start' }}
              onClick={() => cambia(efectos.filter((_, m) => m !== i))}
            >
              Quitar este efecto
            </Accion>
          </Columna>
        )
      })}
      <Accion
        style={{ alignSelf: 'flex-start' }}
        onClick={() =>
          cambia([...efectos, { ...EN_BLANCO, paso: evoluciona ? 'clase' : 'fits' }])
        }
      >
        + Añadir efecto
      </Accion>
    </Columna>
  )
}
