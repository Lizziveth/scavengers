import {
  conAmbito,
  conDano,
  EN_BLANCO,
  QUE_CAMBIA,
  unidades,
  type Formulario,
} from '../../lib/calculadora/formulario.ts'
import {
  DANOS,
  ETIQUETAS,
  PASOS,
  type Paso,
  type Que,
} from '../../lib/calculadora/tipos.ts'
import { useTipos } from '../../lib/calculadora/nuevosTipos.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { Selector, type Opcion } from '../../piezas/Selector.tsx'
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
] as const
/** Lo que cambia un fit en la calculadora de quien lo tiene */
export function Efectos({ efectos, cambia, falta, evoluciona }: Props) {
  useTipos()
  const pon = (cual: number, cambios: Partial<Formulario>) =>
    cambia(
      efectos.map((f, i) => {
        if (i !== cual) return f
        const nuevo = { ...f, ...cambios }
        const posibles = unidades(nuevo.que)
        if (!posibles.includes(nuevo.unidad)) nuevo.unidad = posibles[0]
        return nuevo
      }),
    )
  return (
    <Columna g={16}>
      {efectos.map((f, i) => {
        // Un fit puede contar en dos tipos a la vez: "elemental,magica"
        const varios = f.cual.split(',').map((e) => ETIQUETAS[e] ?? e)
        const suelto: Opcion[] =
          varios.length > 1 ? [[f.cual, varios.join(' y ')] as const] : []
        return (
          <Columna key={i} g={8} className="hundida">
            <Fila g={8} alinea="flex-start">
              <Columna llena>
                <Selector
                  etiqueta="Qué cambia"
                  opciones={QUE_CAMBIA}
                  value={f.que}
                  onChange={(e) => pon(i, { que: e.target.value as Que })}
                />
              </Columna>
              <div style={{ width: 112 }}>
                <CampoTexto
                  etiqueta="Cuánto"
                  value={f.cuanto}
                  placeholder="+15"
                  error={falta && !f.cuanto.trim() ? 'Falta' : undefined}
                  onChange={(e) => pon(i, { cuanto: e.target.value })}
                />
              </div>
              <div style={{ width: 112 }}>
                <Selector
                  etiqueta="En"
                  opciones={unidades(f.que)}
                  value={f.unidad}
                  onChange={(e) =>
                    pon(i, { unidad: e.target.value as Formulario['unidad'] })
                  }
                />
              </div>
            </Fila>
            {conAmbito(f.que) && (
              <Selector
                etiqueta="En qué habilidades"
                vacio="En todas"
                opciones={[...suelto, ...Object.entries(ETIQUETAS)]}
                value={f.cual}
                onChange={(e) => {
                  const cual = e.target.value
                  pon(i, { cual, donde: cual ? 'etiquetas' : 'todas' })
                }}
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
        onClick={() => cambia([...efectos, { ...EN_BLANCO, paso: 'fits' }])}
      >
        + Añadir efecto
      </Accion>
    </Columna>
  )
}
