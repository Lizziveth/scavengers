import { useState } from 'react'
import { useSWRConfig } from 'swr'
import { RejillaDeBonos } from '../../hoja/RejillaDeBonos.tsx'
import { useAvisar } from '../../lib/avisos.ts'
import type { ObjetoDeWiki } from '../../lib/mecanicas/tipos.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Campo, CampoTexto } from '../../piezas/Campo.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Panel } from '../../piezas/Panel.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
type Props = {
  set: string
  piezas: ObjetoDeWiki[]
  /** Se acaban de crear con el set */
  recien?: boolean
  cierra: () => void
}
/** Casco, Capa… y Accesorio 1, Accesorio 2 si hay varios */
function enPocas(piezas: ObjetoDeWiki[], i: number) {
  const { puesto, nombre } = piezas[i]
  if (!puesto) return nombre
  const iguales = piezas.filter((p) => p.puesto === puesto)
  return iguales.length > 1 ? `${puesto} ${iguales.indexOf(piezas[i]) + 1}` : puesto
}
/** Lo que da cada pieza de un set, una detrás de otra */
export function PiezasDeSet({ set, piezas, recien, cierra }: Props) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const [lista, setLista] = useState(piezas)
  const [cual, setCual] = useState(0)
  const [guardando, setGuardando] = useState(false)
  const [falta, setFalta] = useState(false)
  const esta = lista[cual]
  const cambia = (cambios: Partial<ObjetoDeWiki>) =>
    setLista(lista.map((p, i) => (i === cual ? { ...p, ...cambios } : p)))
  async function guarda() {
    const sinNombre = lista.findIndex((p) => !p.nombre.trim())
    if (sinNombre >= 0) {
      setCual(sinNombre)
      return setFalta(true)
    }
    setGuardando(true)
    const tocadas = lista.filter((p, i) => p !== piezas[i])
    const r = await Promise.all(
      tocadas.map(({ id, nombre, bonos, efecto, ranuras, imagen }) =>
        supabase
          .from('objetos')
          .update({ nombre: nombre.trim(), bonos, efecto, ranuras, imagen })
          .eq('id', id)
          .select('id'),
      ),
    )
    await mutate(() => true)
    setGuardando(false)
    if (r.some((x) => x.error || !x.data.length)) {
      return avisar({
        tipo: 'mal',
        texto: 'Alguna pieza no se ha guardado. Vuelve a intentarlo',
      })
    }
    avisar({ tipo: 'bien', texto: `Piezas de ${set} guardadas` })
    cierra()
  }
  return (
    <Panel
      titulo={`Piezas de ${set}`}
      cierra={cierra}
      ancho={560}
      pie={
        <>
          <Boton tipo="primario" onClick={guarda} cargando={guardando && 'Guardando…'}>
            Guardar las piezas
          </Boton>
          {cual < lista.length - 1 && (
            <Boton onClick={() => setCual(cual + 1)}>
              Siguiente: {enPocas(lista, cual + 1)}
            </Boton>
          )}
        </>
      }
    >
      {recien && (
        <p className="suave">
          El set y sus piezas ya están creados. Pon lo que da cada una, o ciérralo y
          hazlo en otro momento.
        </p>
      )}
      <Fila g={8} role="group" aria-label="Pieza" style={{ flexWrap: 'wrap' }}>
        {lista.map((p, i) => (
          <Filtro key={p.id} activo={i === cual} alPulsar={() => setCual(i)}>
            {enPocas(lista, i)}
          </Filtro>
        ))}
      </Fila>
      <Fila key={esta.id} g={24} alinea="flex-end">
        <SubeImagen
          imagen={esta.imagen}
          alSubir={(imagen) => cambia({ imagen })}
          arco={false}
          estilo={{ width: 128, height: 128 }}
        />
        <Columna g={16} llena>
          <CampoTexto
            etiqueta="Nombre"
            value={esta.nombre}
            error={falta && !esta.nombre.trim() ? 'Falta el nombre' : undefined}
            onChange={(e) => cambia({ nombre: e.target.value })}
          />
          <CampoNumero
            etiqueta="Ranuras de carta"
            valor={esta.ranuras}
            cambia={(n) => cambia({ ranuras: Math.max(0, Math.round(n)) })}
          />
        </Columna>
      </Fila>
      <RejillaDeBonos bonos={esta.bonos} cambia={(bonos) => cambia({ bonos })} />
      <Campo etiqueta="Qué hace, si hace algo más">
        {(union) => (
          <textarea
            className="hueco"
            rows={3}
            value={esta.efecto ?? ''}
            onChange={(e) => cambia({ efecto: e.target.value || null })}
            {...union}
          />
        )}
      </Campo>
    </Panel>
  )
}
