import { useState } from 'react'
import { useAvisar } from '../../lib/avisos.ts'
import { aEfecto, aFormulario } from '../../lib/calculadora/formulario.ts'
import { leeDe } from '../../lib/campos.ts'
import { NOMBRES, SIGLAS } from '../../lib/hoja/tipos.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import type { FitDeWiki } from '../../lib/mecanicas/tipos.ts'
import { useWiki } from '../../lib/wiki.ts'
import { Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
import { CampoElemento } from './CampoElemento.tsx'
import { Efectos } from './Efectos.tsx'
const TIPOS = [
  ['estadistica', 'De una estadística'],
  ['clase', 'De una clase'],
  ['raza', 'De una raza'],
  ['natural', 'Natural'],
] as const
const SUMAN = SIGLAS.map((s) => [s, `${s}, ${NOMBRES[s].toLowerCase()}`] as const)
export function EditarFitDeWiki({
  cosa,
  cierra,
}: {
  cosa?: FitDeWiki
  cierra: () => void
}) {
  const { guarda, borra } = useWiki('fits')
  const avisar = useAvisar()
  const { data: origenes = [] } = useClasesYRazas()
  const [tipo, setTipo] = useState<string>(cosa?.tipo ?? 'estadistica')
  const [formas, setFormas] = useState(() => cosa?.bonos.map(aFormulario) ?? [])
  const [tocados, setTocados] = useState(false)
  const [falta, setFalta] = useState(false)
  const [aMano, setAMano] = useState(cosa?.a_mano ?? false)
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const suyos = origenes
    .filter((o) => o.tipo === tipo)
    .map((o) => [String(o.id), o.nombre] as const)
  async function alGuardar(campos: FormData) {
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = texto('nombre')
    const efectos = formas.map((f) => aEfecto(f, nombre))
    if (efectos.includes(null)) {
      avisar({ tipo: 'mal', texto: 'Hay un efecto sin terminar' })
      return setFalta(true)
    }
    const datos = {
      nombre,
      tipo,
      stat: oNada('stat'),
      origen_id: numero('origen') || null,
      peso: texto('peso') ? numero('peso') : null,
      requisito: oNada('requisito'),
      efecto: texto('efecto'),
      elemento: oNada('elemento'),
      a_mano: (tipo === 'clase' || tipo === 'raza') && aMano,
      // Sin tocar, se queda tal como estaba
      bonos: tocados ? efectos : (cosa?.bonos ?? []),
      oculta,
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa?.nombre ?? 'Nuevo fit'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto: 'Si alguien lo tiene en su hoja, no se borra: quítalo antes de ahí.',
          hazlo: async () => {
            if (await borra(cosa.id, cosa.nombre)) cierra()
          },
        }
      }
    >
      <CampoTexto
        etiqueta="Nombre"
        name="nombre"
        defaultValue={cosa?.nombre}
        required
      />
      <div className="mitades">
        <Selector
          etiqueta="Tipo"
          opciones={TIPOS}
          value={tipo}
          onChange={(e) => setTipo(e.target.value)}
        />
        {tipo === 'estadistica' && (
          <Selector
            etiqueta="Estadística"
            name="stat"
            opciones={SUMAN}
            defaultValue={cosa?.stat ?? 'STR'}
          />
        )}
        {(tipo === 'clase' || tipo === 'raza') && (
          <Selector
            key={`${tipo}-${suyos.length}`}
            etiqueta={tipo === 'clase' ? 'Clase' : 'Raza'}
            name="origen"
            vacio="Sin decir"
            opciones={suyos}
            defaultValue={cosa?.origen_id ?? ''}
          />
        )}
        <CampoTexto
          etiqueta="Peso. Vacío si no se sabe"
          name="peso"
          inputMode="numeric"
          pattern="[0-9]*"
          defaultValue={cosa?.peso ?? ''}
        />
        <CampoTexto
          etiqueta="Qué pide"
          name="requisito"
          defaultValue={cosa?.requisito ?? ''}
        />
        {tipo === 'clase' && <CampoElemento valor={cosa?.elemento} />}
      </div>
      {(tipo === 'clase' || tipo === 'raza') && (
        <Fila g={16}>
          <Interruptor nombre="Solo a mano" encendido={aMano} cambia={setAMano} />
          Solo a mano: no llega con la {tipo}, lo pones tú en la hoja que quieras
        </Fila>
      )}
      <CampoLargo
        etiqueta="Qué hace, con palabras"
        name="efecto"
        rows={4}
        defaultValue={cosa?.efecto}
        required
      />
      <h3 className="t-boton">Lo que cambia en la calculadora</h3>
      <Efectos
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
