import { useState } from 'react'
import { useSWRConfig } from 'swr'
import { useAvisar } from '../../lib/avisos.ts'
import { aEfecto, aFormulario } from '../../lib/calculadora/formulario.ts'
import { leeDe } from '../../lib/campos.ts'
import type { Conjunto } from '../../lib/hoja/conjuntos.ts'
import { aBonos, deBonos } from '../../lib/mecanicas/bonos.ts'
import { useObjetosDeWiki } from '../../lib/mecanicas/pedir.ts'
import { aLineas } from '../../lib/pares.ts'
import { supabase } from '../../lib/supabase.ts'
import { useWiki } from '../../lib/wiki.ts'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Elegidas } from '../../piezas/Elegidas.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
import { Efectos } from './Efectos.tsx'
type Props = { cosa?: Conjunto; cierra: () => void }
export function EditarConjuntoDeWiki({ cosa, cierra }: Props) {
  const { guarda, borra } = useWiki('conjuntos')
  const avisar = useAvisar()
  const { data: objetos = [] } = useObjetosDeWiki()
  const [formas, setFormas] = useState(() => cosa?.efectos.map(aFormulario) ?? [])
  const [falta, setFalta] = useState(false)
  const [pide, setPide] = useState(cosa?.pide ?? 0)
  const { mutate } = useSWRConfig()
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const deAntes = objetos.filter((o) => cosa && o.conjunto === cosa.nombre)
  /** null: no se han tocado */
  const [elegidas, setElegidas] = useState<number[] | null>(null)
  const suyas = elegidas ?? deAntes.map((o) => o.id)
  /** Las piezas se apuntan en cada objeto. Una pieza es de un solo set */
  async function ponPiezas(nombre: string) {
    if (!elegidas) return true
    const entran = elegidas.filter((id) => !deAntes.some((o) => o.id === id))
    const salen = deAntes.map((o) => o.id).filter((id) => !elegidas.includes(id))
    for (const [conjunto, ids] of [
      [nombre, entran],
      [null, salen],
    ] as const) {
      if (!ids.length) continue
      const { error } = await supabase
        .from('objetos')
        .update({ conjunto })
        .in('id', ids)
      if (error) return false
    }
    await mutate(() => true)
    return true
  }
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
      pide: pide || null,
      oculta,
    }
    if (!(await guarda(cosa?.id ?? null, datos, nombre))) return
    if (!(await ponPiezas(nombre))) {
      return avisar({ tipo: 'mal', texto: 'El set se ha guardado, pero no sus piezas' })
    }
    cierra()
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
      <Elegidas
        etiqueta={`Piezas, ${suyas.length}`}
        vacio="Añade un objeto"
        opciones={objetos
          .filter((o) => !suyas.includes(o.id))
          .map((o) => {
            const otro = o.conjunto && o.conjunto !== cosa?.nombre
            return [String(o.id), otro ? `${o.nombre} (${o.conjunto})` : o.nombre]
          })}
        elegidas={suyas.map((id) => ({
          clave: String(id),
          texto: objetos.find((o) => o.id === id)?.nombre ?? '',
        }))}
        anade={(id) => setElegidas([...suyas, Number(id)])}
        quita={(id) => setElegidas(suyas.filter((x) => x !== Number(id)))}
      />
      <CampoNumero
        etiqueta="Cuántas piezas hay que llevar puestas"
        valor={pide}
        cero="Todas"
        cambia={(n) => setPide(Math.max(0, Math.round(n)))}
      />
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
