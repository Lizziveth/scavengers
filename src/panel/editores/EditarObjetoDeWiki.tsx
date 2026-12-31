import { useState } from 'react'
import { leeDe } from '../../lib/campos.ts'
import { PUESTOS } from '../../lib/hoja/equipo.ts'
import { aBonos, deBonos } from '../../lib/mecanicas/bonos.ts'
import { useObjetosDeWiki } from '../../lib/mecanicas/pedir.ts'
import type { ObjetoDeWiki } from '../../lib/mecanicas/tipos.ts'
import { aSlug } from '../../lib/slug.ts'
import { useWiki } from '../../lib/wiki.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
/** En la wiki un accesorio no dice en cuál de los cuatro huecos va */
const SITIOS = [...new Set(PUESTOS.map((p) => p.replace(/ \d$/, '')))]
export function EditarObjetoDeWiki({
  cosa,
  cierra,
}: {
  cosa?: ObjetoDeWiki
  cierra: () => void
}) {
  const { guarda, borra } = useWiki('objetos')
  const { data: objetos = [] } = useObjetosDeWiki()
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const [imagen, setImagen] = useState(cosa?.imagen ?? null)
  const conjuntos = [...new Set(objetos.flatMap((o) => o.conjunto ?? []))]
  async function alGuardar(campos: FormData) {
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = texto('nombre')
    const siNo = Object.entries(cosa?.bonos ?? {}).filter(
      ([, valor]) => typeof valor === 'boolean',
    )
    const datos = {
      slug: cosa?.slug ?? aSlug(nombre),
      nombre,
      subtitulo: oNada('subtitulo'),
      puesto: oNada('puesto'),
      conjunto: oNada('conjunto'),
      ranuras: Math.max(0, numero('ranuras')),
      bonos: { ...Object.fromEntries(siNo), ...aBonos(texto('bonos')) },
      efecto: oNada('efecto'),
      historia: oNada('historia'),
      orden: numero('orden'),
      imagen,
      oculta,
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa?.nombre ?? 'Nuevo objeto'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto: 'Quien lo lleva lo conserva en su hoja, pero sin página en la wiki.',
          hazlo: async () => {
            if (await borra(cosa.id, cosa.nombre)) cierra()
          },
        }
      }
    >
      <Fila g={24} alinea="flex-end">
        <SubeImagen
          imagen={imagen}
          alSubir={setImagen}
          arco={false}
          estilo={{ width: 128, height: 128 }}
        />
        <Columna g={16} llena>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={cosa?.nombre}
            required
          />
          <CampoTexto
            etiqueta="Debajo del nombre"
            name="subtitulo"
            placeholder="El Telar de la Voz Olvidada"
            defaultValue={cosa?.subtitulo ?? ''}
          />
        </Columna>
      </Fila>
      <div className="mitades">
        <Selector
          etiqueta="Puesto"
          name="puesto"
          vacio="No se equipa"
          opciones={SITIOS}
          defaultValue={cosa?.puesto ?? ''}
        />
        <CampoTexto
          etiqueta="Conjunto, si es de alguno"
          name="conjunto"
          list="conjuntos"
          defaultValue={cosa?.conjunto ?? ''}
        />
        <CampoTexto
          etiqueta="Ranuras de carta"
          name="ranuras"
          inputMode="numeric"
          defaultValue={cosa?.ranuras ?? 0}
        />
        <CampoTexto
          etiqueta="Orden en la lista"
          name="orden"
          inputMode="numeric"
          defaultValue={cosa?.orden ?? 100}
        />
      </div>
      <datalist id="conjuntos">
        {conjuntos.map((c) => (
          <option key={c}>{c}</option>
        ))}
      </datalist>
      <CampoLargo
        etiqueta="Lo que suma, uno por línea. DEX: +70"
        name="bonos"
        rows={4}
        defaultValue={deBonos(cosa?.bonos)}
      />
      <CampoLargo
        etiqueta="Qué hace"
        name="efecto"
        rows={3}
        defaultValue={cosa?.efecto ?? ''}
      />
      <CampoLargo
        etiqueta="Su historia. Escribe [[Bonta]] para enlazar algo de la wiki"
        name="historia"
        rows={6}
        defaultValue={cosa?.historia ?? ''}
      />
    </VentanaDeWiki>
  )
}
