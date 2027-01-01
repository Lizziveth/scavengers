import { useState } from 'react'
import { useTipos } from '../../lib/calculadora/nuevosTipos.ts'
import { aEfecto, aFormulario } from '../../lib/calculadora/formulario.ts'
import { ETIQUETAS } from '../../lib/calculadora/tipos.ts'
import { useAvisar } from '../../lib/avisos.ts'
import { leeDe } from '../../lib/campos.ts'
import { NOMBRES_DE_ELEMENTOS } from '../../lib/hoja/elementalista.ts'
import { probar } from '../../lib/formulas/probar.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import type { HabilidadDeWiki } from '../../lib/mecanicas/tipos.ts'
import { aParejas, deParejas } from '../../lib/pares.ts'
import { TIPOS, type TipoDeHabilidad } from '../../lib/tipos.ts'
import { useWiki } from '../../lib/wiki.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
import { Efectos } from './Efectos.tsx'
type Props = { cosa?: HabilidadDeWiki; cierra: () => void }
export function EditarHabilidadDeWiki({ cosa, cierra }: Props) {
  useTipos()
  const { guarda, borra } = useWiki('habilidades')
  const { data: origenes = [] } = useClasesYRazas()
  const [tipo, setTipo] = useState<TipoDeHabilidad>(cosa?.tipo ?? 'dano')
  const [formula, setFormula] = useState(cosa?.formula ?? '')
  const [critico, setCritico] = useState(cosa?.critico ?? false)
  const [pendiente, setPendiente] = useState(cosa?.formula_estado === 'pendiente')
  const [etiquetas, setEtiquetas] = useState(cosa?.etiquetas ?? [])
  const avisar = useAvisar()
  const [formas, setFormas] = useState(() => cosa?.efectos?.map(aFormulario) ?? [])
  const [tocados, setTocados] = useState(false)
  const [falta, setFalta] = useState(false)
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const prueba = formula.trim() ? probar(formula) : null
  async function alGuardar(campos: FormData) {
    if (prueba && !prueba.bien) return
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = texto('nombre')
    const efectos = formas.map((f) => aEfecto(f, nombre))
    if (efectos.includes(null)) {
      avisar({ tipo: 'mal', texto: 'Hay un efecto sin terminar' })
      return setFalta(true)
    }
    const sin = pendiente ? 'pendiente' : 'no_lleva'
    const datos = {
      nombre,
      nombre_en: oNada('nombre_en'),
      origen_id: numero('origen'),
      tipo,
      efecto: texto('efecto'),
      coste: oNada('coste'),
      elemento: oNada('elemento'),
      formula: formula.trim() || null,
      formula_estado: formula.trim() ? 'lista' : sin,
      critico,
      datos: aParejas(texto('datos')),
      etiquetas,
      oculta,
      // Sin tocar, se queda tal como estaba
      ...(tocados && { efectos }),
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa?.nombre ?? 'Nueva habilidad'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto: 'Desaparece también de las hojas que la tienen.',
          hazlo: async () => {
            if (await borra(cosa.id, cosa.nombre)) cierra()
          },
        }
      }
    >
      <div className="mitades">
        <CampoTexto
          etiqueta="Nombre"
          name="nombre"
          defaultValue={cosa?.nombre}
          required
        />
        <CampoTexto
          etiqueta="En inglés, si cambia"
          name="nombre_en"
          defaultValue={cosa?.nombre_en ?? ''}
        />
        <Selector
          key={origenes.length}
          etiqueta="Clase, raza o poder"
          name="origen"
          vacio="Elige"
          opciones={origenes.map((o) => [String(o.id), o.nombre] as const)}
          defaultValue={cosa?.origen_id ?? ''}
          required
        />
        <Selector
          etiqueta="Tipo"
          opciones={Object.entries(TIPOS)}
          value={tipo}
          onChange={(e) => setTipo(e.target.value as TipoDeHabilidad)}
        />
        <CampoTexto etiqueta="Coste" name="coste" defaultValue={cosa?.coste ?? ''} />
        <CampoTexto
          etiqueta="Elemento. Un elementalista solo la ve si lo tiene"
          name="elemento"
          list="elementos"
          defaultValue={cosa?.elemento ?? ''}
        />
        <datalist id="elementos">
          {NOMBRES_DE_ELEMENTOS.map((e) => (
            <option key={e} value={e} />
          ))}
        </datalist>
      </div>
      <CampoLargo
        etiqueta="Qué hace"
        name="efecto"
        rows={5}
        defaultValue={cosa?.efecto}
      />
      <CampoTexto
        etiqueta="Fórmula"
        value={formula}
        placeholder="(STR + 1D10) × enemigos"
        error={prueba && !prueba.bien ? prueba.error : undefined}
        onChange={(e) => setFormula(e.target.value)}
      />
      {!formula.trim() && (
        <Fila g={16}>
          <Interruptor
            nombre="Le falta la fórmula"
            encendido={pendiente}
            cambia={setPendiente}
          />
          Le falta la fórmula: sale en Fórmulas pendientes
        </Fila>
      )}
      <Fila g={16}>
        <Interruptor
          nombre="Puede ser crítico"
          encendido={critico}
          cambia={setCritico}
        />
        Puede ser crítico
      </Fila>
      <CampoLargo
        etiqueta="Otros datos, uno por línea. Dura: 12 rondas"
        name="datos"
        rows={3}
        defaultValue={deParejas(cosa?.datos)}
      />
      <Columna g={8}>
        <span>Qué clase de ataque es. Decide qué bonos le tocan</span>
        <Fila g={8} style={{ flexWrap: 'wrap' }}>
          {Object.entries(ETIQUETAS).map(([valor, texto]) => {
            const esta = etiquetas.includes(valor)
            return (
              <Filtro
                key={valor}
                activo={esta}
                alPulsar={() =>
                  setEtiquetas(
                    esta ? etiquetas.filter((x) => x !== valor) : [...etiquetas, valor],
                  )
                }
              >
                {texto}
              </Filtro>
            )
          })}
        </Fila>
      </Columna>
      <h3 className="t-boton">Lo que hace al encenderla en Modificadores</h3>
      <Efectos
        evoluciona
        efectos={formas}
        falta={falta}
        cambia={(nuevas) => {
          setTocados(true)
          setFormas(nuevas)
        }}
      />
    </VentanaDeWiki>
  )
}
