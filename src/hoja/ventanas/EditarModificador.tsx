import { useState } from 'react'
import { crece, enCombate } from '../../lib/calculadora/combate.ts'
import { describir } from '../../lib/calculadora/describir.ts'
import {
  aEfecto,
  aFormulario,
  cambiado,
  conAmbito,
  conDano,
  controlDe,
  EN_BLANCO,
  faltaElegir,
  unidades,
  type Formulario,
} from '../../lib/calculadora/formulario.ts'
import {
  DANOS,
  PASOS,
  type Efecto,
  type Modificador,
  type Paso,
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
import { EnQueHabilidades } from '../../piezas/EnQueHabilidades.tsx'
import { QueCambia } from '../../piezas/QueCambia.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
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
  const [cargas, setCargas] = useState(
    m?.control === 'contador' && !m.efectos.some(crece),
  )
  const [rondas, setRondas] = useState(m?.rondas ?? 0)
  const [fijado, setFijado] = useState(m?.fijado ?? false)
  const [tocado, setTocado] = useState(false)
  const [falta, setFalta] = useState(false)
  const [borrando, setBorrando] = useState(false)
  const f = formas[cual]
  function cambia(cambios: Partial<Formulario>) {
    setTocado(true)
    setFormas(formas.map((x, i) => (i === cual ? cambiado(x, cambios) : x)))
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
  const listas = {
    grupo: [...new Set(filas.map((x) => x.grupo))],
    origen: clases.map((o) => [o.slug, o.nombre] as const),
    habilidad: [...new Set(filas.map((x) => x.habilidad.nombre))],
  }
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
      <QueCambia que={f.que} cambia={(que) => cambia({ que })} />
      {f.que !== 'sin_defensa' && (
        <div className="mitades">
          <CampoTexto
            etiqueta="Cuánto"
            value={f.cuanto}
            placeholder="+15"
            error={
              falta && !efectos[cual] && !faltaElegir(f)
                ? 'Un número o una fórmula'
                : undefined
            }
            onChange={(e) => cambia({ cuanto: e.target.value })}
          />
          <Selector
            etiqueta="En"
            opciones={unidades(f.que)}
            value={f.unidad}
            onChange={(e) => cambia({ unidad: e.target.value as Formulario['unidad'] })}
          />
        </div>
      )}
      {conAmbito(f.que) && (
        <EnQueHabilidades
          f={f}
          cambia={cambia}
          listas={listas}
          error={falta && faltaElegir(f) ? 'Falta elegir' : undefined}
        />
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
              ['ronda', 'Por cada ronda encendido'],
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
