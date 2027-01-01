import { useState } from 'react'
import { useAvisar } from '../../lib/avisos.ts'
import { aEfecto, aFormulario } from '../../lib/calculadora/formulario.ts'
import { leeDe } from '../../lib/campos.ts'
import type { Conjunto } from '../../lib/hoja/conjuntos.ts'
import { aBonos, deBonos } from '../../lib/mecanicas/bonos.ts'
import { useObjetosDeWiki } from '../../lib/mecanicas/pedir.ts'
import { aLineas } from '../../lib/pares.ts'
import { useWiki } from '../../lib/wiki.ts'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
import { Efectos } from './Efectos.tsx'
type Props = { cosa?: Conjunto; cierra: () => void }
export function EditarConjuntoDeWiki({ cosa, cierra }: Props) {
  const { guarda, borra } = useWiki('conjuntos')
  const avisar = useAvisar()
  const { data: objetos = [] } = useObjetosDeWiki()
  const [formas, setFormas] = useState(() => cosa?.efectos.map(aFormulario) ?? [])
  const [falta, setFalta] = useState(false)
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const piezas = objetos.filter((o) => cosa && o.conjunto === cosa.nombre)
  async function alGuardar(campos: FormData) {
    const { texto } = leeDe(campos)
    const nombre = texto('nombre')
    const efectos = formas.map((f) => aEfecto(f, nombre))
    if (efectos.includes(null)) {
      avisar({ tipo: 'mal', texto: 'Hay un efecto sin terminar' })
      return setFalta(true)
    }
    const datos = {
      nombre,
      efecto: texto('efecto'),
      bonos: aBonos(texto('bonos')),
      cartas: aLineas(texto('cartas')),
      efectos,
      oculta,
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa?.nombre ?? 'Nuevo set'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto: 'Sus piezas se quedan, pero ya no forman un set.',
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
      <p className="t-dato suave">
        {piezas.length
          ? `Piezas: ${piezas.map((o) => o.nombre).join(', ')}. `
          : 'Todavía no tiene piezas. '}
        Se eligen al editar cada objeto, en Conjunto.
      </p>
      <CampoLargo
        etiqueta="Qué hace completo"
        name="efecto"
        rows={3}
        defaultValue={cosa?.efecto}
      />
      <CampoLargo
        etiqueta="Lo que suma completo, uno por línea. STR: +500"
        name="bonos"
        rows={4}
        defaultValue={deBonos(cosa?.bonos)}
      />
      <CampoLargo
        etiqueta="Si es de cartas, sus nombres, uno por línea"
        name="cartas"
        rows={3}
        defaultValue={cosa?.cartas.join('\n')}
      />
      <span>Lo que cambia en la calculadora</span>
      <Efectos efectos={formas} cambia={setFormas} falta={falta} />
    </VentanaDeWiki>
  )
}
