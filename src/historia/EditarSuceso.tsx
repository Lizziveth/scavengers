import { useState } from 'react'
import { leeDe } from '../lib/campos.ts'
import type { DelMundo } from '../lib/historia/tipos.ts'
import { useWiki } from '../lib/wiki.ts'
import { CampoLargo, CampoTexto } from '../piezas/Campo.tsx'
import { VentanaDeWiki } from '../piezas/VentanaDeWiki.tsx'
type Props = {
  suceso?: DelMundo
  grupos: string[]
  /** El siguiente al último, para los nuevos */
  momento: number
  cierra: () => void
}
/** Un hecho de la línea de tiempo */
export function EditarSuceso({ suceso: s, grupos, momento, cierra }: Props) {
  const { guarda, borra } = useWiki('mundo')
  const [oculta, setOculta] = useState(s?.oculta ?? false)
  async function alGuardar(campos: FormData) {
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = texto('nombre')
    const datos = {
      slug: s?.slug ?? `tiempo-${Date.now()}`,
      tipo: 'hito',
      nombre,
      subtitulo: oNada('grupo'),
      contenido: texto('contenido'),
      resumen: oNada('quienes'),
      orden: numero('momento'),
      oculta,
    }
    if (await guarda(s?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={s?.nombre ?? 'Nuevo suceso'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        s && {
          que: s.nombre,
          texto: 'Se quita de la línea de tiempo.',
          hazlo: async () => {
            if (await borra(s.id, s.nombre)) cierra()
          },
        }
      }
    >
      <CampoTexto etiqueta="Qué pasó" name="nombre" defaultValue={s?.nombre} required />
      <div className="mitades">
        <CampoTexto
          etiqueta="Grupo"
          name="grupo"
          list="grupos-del-tiempo"
          defaultValue={s?.subtitulo ?? ''}
        />
        <CampoTexto
          etiqueta="Momento. Con el mismo, pasan a la vez"
          name="momento"
          inputMode="numeric"
          defaultValue={s?.orden ?? momento}
        />
      </div>
      <datalist id="grupos-del-tiempo">
        {grupos.map((g) => (
          <option key={g} value={g} />
        ))}
      </datalist>
      <CampoLargo
        etiqueta="Qué más pasó, una cosa por línea"
        name="contenido"
        rows={6}
        defaultValue={s?.contenido}
      />
      <CampoTexto
        etiqueta="Quiénes estaban"
        name="quienes"
        defaultValue={s?.resumen ?? ''}
      />
    </VentanaDeWiki>
  )
}
