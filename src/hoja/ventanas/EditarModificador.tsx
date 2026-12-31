import { useState } from 'react'
import { enCombate } from '../../lib/calculadora/combate.ts'
import { describir } from '../../lib/calculadora/describir.ts'
import {
  aEfecto,
  aFormulario,
  conAmbito,
  conDano,
  controlDe,
  EN_BLANCO,
  QUE_CAMBIA,
  unidades,
  type Formulario,
} from '../../lib/calculadora/formulario.ts'
import {
  DANOS,
  ETIQUETAS,
  PASOS,
  type Efecto,
  type Modificador,
  type Paso,
  type Que,
} from '../../lib/calculadora/tipos.ts'
import { sinError, type Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { numero } from '../../lib/numeros.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Condicion } from '../../piezas/Condicion.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { Contador } from '../../piezas/Contador.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { Selector, type Opcion } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const DONDE: [Formulario['donde'], string][] = [
  ['todas', 'Todas'],
  ['grupo', 'Un grupo'],
  ['etiquetas', 'Un tipo'],
  ['origen', 'Una clase o raza'],
  ['habilidad', 'Una habilidad'],
]
const NOMBRE_DE_CUAL = {
  todas: '',
  grupo: 'Grupo',
  etiquetas: 'Tipo',
  origen: 'Clase o raza',
  habilidad: 'Habilidad',
}
type Props = {
  c: Calculadora
  /** Sin modificador, es uno nuevo */
  m?: Modificador
  /** Si sale de un objeto, solo cuenta cuando está puesto */
  objeto?: { id: number; nombre: string }
  cierra: () => void
}
export function EditarModificador({ c, m, objeto, cierra }: Props) {
  const { hoja, mods, ronda, filas, elegida } = c
  const { data: origenes = [] } = useOrigenes()
  const [nombre, setNombre] = useState(m?.nombre ?? objeto?.nombre ?? '')
  const [formas, setFormas] = useState<Formulario[]>(
    m?.efectos.length ? m.efectos.map(aFormulario) : [EN_BLANCO],
  )
  const [cual, setCual] = useState(0)
  const [cargas, setCargas] = useState(m?.control === 'contador')
  const [rondas, setRondas] = useState(m?.rondas ?? 0)
  const [fijado, setFijado] = useState(m?.fijado ?? false)
  const [tocado, setTocado] = useState(false)
  const [falta, setFalta] = useState(false)
  const [borrando, setBorrando] = useState(false)
  const f = formas[cual]
  function cambia(cambios: Partial<Formulario>) {
    setTocado(true)
    setFormas(
      formas.map((x, i) => {
        if (i !== cual) return x
        const nuevo = { ...x, ...cambios }
        const posibles = unidades(nuevo.que)
        if (!posibles.includes(nuevo.unidad)) nuevo.unidad = posibles[0]
        return nuevo
      }),
    )
  }
  const efectos = formas.map((x) => aEfecto(x, nombre))
  const bien = efectos.every((e) => e !== null)
  const suyos = tocado || !m ? efectos.filter((e): e is Efecto => !!e) : m.efectos
  const detalle = suyos.map((e) => describir(e)).join(', ')
  const nuevo = {
    nombre: nombre.trim(),
    // El texto escrito a mano se queda mientras no cambie lo que hace
    detalle: m && !tocado ? m.detalle : detalle,
    control: controlDe(suyos, cargas, m),
    rondas: rondas || null,
    quedan: rondas || null,
    fijado,
    efectos: suyos,
  } as const
  async function guarda() {
    if (!nuevo.nombre || !bien) return setFalta(true)
    const propio = {
      origen: objeto ? 'Equipo' : 'Propios',
      propio: !objeto,
      objeto_id: objeto?.id ?? null,
      encendido: true,
      valor: nuevo.control === 'contador' ? 1 : 0,
      orden: mods.length + 1,
    }
    if (await c.crea(m ? nuevo : { ...nuevo, ...propio }, m?.id)) cierra()
  }
  /** Lo que hace la habilidad elegida sin él y con él */
  function compara() {
    if (!elegida || !bien) return null
    const sin = mods.filter((x) => x.id !== m?.id)
    const este = { ...m, ...nuevo, id: -1, encendido: true, valor: 1, opciones: [] }
    const con = [...sin, { ...este, objeto_id: null } as unknown as Modificador]
    const [a, b] = [sin, con].map((lista) =>
      c.cuenta(elegida, enCombate(hoja, lista, ronda)),
    )
    if (!sinError(a) || !sinError(b)) return null
    const [de, hasta] = [a, b].map((x) => numero(x.normal ?? x.critico ?? 0))
    const { nombre: habilidad } = elegida.habilidad
    if (de === hasta) return `${habilidad} se queda en ${de}.`
    return (
      <>
        {habilidad} pasa de {de} a <b style={{ color: 'var(--texto)' }}>{hasta}</b>.
      </>
    )
  }
  const clases = origenes.filter((o) => filas.some((x) => x.origen === o.slug))
  const opciones: Record<Formulario['donde'], Opcion[]> = {
    todas: [],
    grupo: [...new Set(filas.map((x) => x.grupo))],
    etiquetas: Object.entries(ETIQUETAS),
    origen: clases.map((o) => [o.slug, o.nombre] as const),
    habilidad: filas.map((x) => x.habilidad.nombre),
  }
  const suyas = opciones[f.donde]
  // "fuego,luz" viene de los Excel: son dos tipos a la vez
  const suelta =
    f.cual && !suyas.some((o) => (typeof o === 'string' ? o : o[0]) === f.cual)
  const varias: Opcion[] = suelta
    ? [
        [
          f.cual,
          f.cual
            .split(',')
            .map((e) => ETIQUETAS[e] ?? e)
            .join(' y '),
        ],
      ]
    : []
  if (borrando && m) {
    return (
      <Confirmar
        titulo="Borrar modificador"
        texto={`${m.nombre} sale de esta hoja y deja de contar.`}
        boton="Borrar modificador"
        confirma={() => c.borra(m)}
        cierra={cierra}
      />
    )
  }
  return (
    <Ventana
      titulo={m ? 'Editar modificador' : 'Nuevo modificador'}
      cierra={cierra}
      ancho={600}
    >
      <CampoTexto
        etiqueta="Nombre"
        value={nombre}
        error={falta && !nombre.trim() ? 'Falta el nombre' : undefined}
        onChange={(e) => setNombre(e.target.value)}
      />
      {formas.length > 1 && (
        <Fila g={8} style={{ flexWrap: 'wrap' }} role="group" aria-label="Efectos">
          {efectos.map((e, i) => (
            <Filtro key={i} activo={i === cual} alPulsar={() => setCual(i)}>
              {e ? describir(e) : 'Sin terminar'}
            </Filtro>
          ))}
        </Fila>
      )}
      <Fila g={16} alinea="flex-start">
        <div style={{ flex: 1, minWidth: 0 }}>
          <Selector
            etiqueta="Qué cambia"
            opciones={QUE_CAMBIA}
            value={f.que}
            onChange={(e) => cambia({ que: e.target.value as Que })}
          />
        </div>
        {f.que !== 'sin_defensa' && (
          <>
            <div style={{ width: /[A-Z(]/.test(f.cuanto) ? 208 : 104 }}>
              <CampoTexto
                etiqueta="Cuánto"
                value={f.cuanto}
                placeholder="+15"
                error={falta && !efectos[cual] ? 'Un número o una fórmula' : undefined}
                onChange={(e) => cambia({ cuanto: e.target.value })}
              />
            </div>
            <div style={{ width: 104 }}>
              <Selector
                etiqueta="En"
                opciones={unidades(f.que)}
                value={f.unidad}
                onChange={(e) =>
                  cambia({ unidad: e.target.value as Formulario['unidad'] })
                }
              />
            </div>
          </>
        )}
      </Fila>
      {conAmbito(f.que) && (
        <div className="mitades">
          <Selector
            etiqueta="En qué habilidades"
            opciones={DONDE}
            value={f.donde}
            onChange={(e) =>
              cambia({ donde: e.target.value as Formulario['donde'], cual: '' })
            }
          />
          {f.donde !== 'todas' && (
            <Selector
              etiqueta={NOMBRE_DE_CUAL[f.donde]}
              vacio="Elige"
              opciones={[...varias, ...suyas]}
              value={f.cual}
              error={falta && !f.cual ? 'Falta elegir' : undefined}
              onChange={(e) => cambia({ cual: e.target.value })}
            />
          )}
        </div>
      )}
      {conDano(f.que) && (
        <Selector
          etiqueta="De qué daño"
          opciones={Object.entries(DANOS)}
          value={f.de}
          onChange={(e) => cambia({ de: e.target.value })}
        />
      )}
      <Fila g={16} alinea="flex-end">
        {f.que === 'dano' && f.unidad === '%' && (
          <div style={{ flex: 1, minWidth: 0 }}>
            <Selector
              etiqueta="Paso de la cuenta"
              opciones={Object.entries(PASOS)}
              value={f.paso}
              onChange={(e) => cambia({ paso: e.target.value as Paso })}
            />
          </div>
        )}
        <div style={{ flex: 1, minWidth: 0 }}>
          <Selector
            etiqueta="Cuándo"
            opciones={[
              ['', 'Lo enciendo yo'],
              ['cargas', 'Por cargas'],
              ['impar', 'En rondas impares'],
              ['par', 'En rondas pares'],
              ...(m?.opciones ?? []).map((o) => [o, o] as const),
            ]}
            value={cargas ? 'cargas' : f.cuando}
            onChange={(e) => {
              setCargas(e.target.value === 'cargas')
              cambia({ cuando: e.target.value.replace('cargas', '') })
            }}
          />
        </div>
        <Columna g={8}>
          <span className="t-dato suave">Rondas</span>
          <Fila style={{ height: 48 }}>
            <Contador nombre="Rondas" valor={rondas} max={99} cambia={setRondas} />
          </Fila>
        </Columna>
      </Fila>
      <p className="t-dato suave">
        Los modificadores del mismo paso se suman. Los de pasos distintos se
        multiplican. Con 0 rondas dura hasta que lo apagues.
      </p>
      <Columna g={8}>
        <h3 className="t-dato suave">Así quedará</h3>
        <div inert>
          <Condicion
            nombre={nombre || '[Nombre]'}
            texto={nuevo.detalle || '[qué hace]'}
            encendida
            propia={m ? m.propio : !objeto}
            cambia={() => {}}
          />
        </div>
        <p className="suave" aria-live="polite">
          {compara()}
        </p>
      </Columna>
      <Fila g={16} reparte="space-between">
        <Fila g={8}>
          <Interruptor nombre="Fijado" encendido={fijado} cambia={setFijado} />
          <span>Siempre a mano</span>
        </Fila>
        <Fila g={16}>
          {formas.length > 1 && (
            <Accion
              onClick={() => {
                setTocado(true)
                setFormas(formas.filter((_, i) => i !== cual))
                setCual(0)
              }}
            >
              Quitar este efecto
            </Accion>
          )}
          <Accion
            onClick={() => {
              setTocado(true)
              setFormas([...formas, EN_BLANCO])
              setCual(formas.length)
            }}
          >
            + Otro efecto
          </Accion>
        </Fila>
      </Fila>
      <PieDeVentana>
        {m && (
          <Boton style={{ marginRight: 'auto' }} onClick={() => setBorrando(true)}>
            Borrar
          </Boton>
        )}
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton tipo="primario" onClick={guarda}>
          {m ? 'Guardar modificador' : 'Crear modificador'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
