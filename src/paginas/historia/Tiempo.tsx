import { useState } from 'react'
import { EditarSuceso } from '../../historia/EditarSuceso.tsx'
import { useMundo } from '../../lib/historia/pedir.ts'
import type { DelMundo } from '../../lib/historia/tipos.ts'
import { useNota } from '../../lib/notas.ts'
import { useQuien } from '../../lib/quien.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Boton } from '../../piezas/Boton.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
import { Rombo } from '../../piezas/Rombo.tsx'
import './Tiempo.css'
type PropsSuceso = { suceso: DelMundo; edita?: () => void }
function Suceso({ suceso: s, edita }: PropsSuceso) {
  const mas = s.contenido.split('\n').filter(Boolean)
  return (
    <article className="suceso">
      <div className="de-quien">
        <span className="t-dato laton">
          {s.subtitulo ?? '[grupo]'}
          {s.oculta && ', oculto'}
        </span>
        {edita && (
          <Accion onClick={edita} aria-label={`Editar ${s.nombre}`}>
            Editar
          </Accion>
        )}
      </div>
      <h2 className="t-boton">{s.nombre}</h2>
      {mas.length > 0 && (
        <ul>
          {mas.map((linea) => (
            <li key={linea}>{linea}</li>
          ))}
        </ul>
      )}
      {s.resumen && <p className="t-dato suave">{s.resumen}</p>}
    </article>
  )
}
/** Todo lo que ha pasado, de arriba abajo. Lo que pasó a la vez va en la misma fila */
export default function Tiempo() {
  const { esGM } = useQuien()
  const { data, error, mutate } = useMundo()
  const [elegido, elige] = useNota('grupo')
  const [edita, setEdita] = useState<DelMundo | 'nuevo' | null>(null)
  const todos = (data ?? []).filter((c) => c.tipo === 'hito')
  const grupos = [...new Set(todos.flatMap((s) => s.subtitulo ?? []))]
  const grupo = grupos.includes(elegido) ? elegido : 'Todos'
  const lista = grupo === 'Todos' ? todos : todos.filter((s) => s.subtitulo === grupo)
  const momentos = [...new Set(lista.map((s) => s.orden))]
  const opciones = Object.fromEntries(['Todos', ...grupos].map((g) => [g, g]))
  return (
    <>
      <title>Línea de tiempo, Scavengers</title>
      <Cabecera alto={312}>
        <TituloDePagina
          titulo="Línea de tiempo"
          recuento={data && `${lista.length} sucesos`}
        >
          {esGM && <Boton onClick={() => setEdita('nuevo')}>+ Nuevo suceso</Boton>}
        </TituloDePagina>
        <Filtros
          nombre="Grupo"
          opciones={opciones}
          elegido={grupo}
          elige={(cual) => elige(cual === 'Todos' ? '' : cual)}
        />
      </Cabecera>
      <div className="margen" style={{ paddingTop: 56 }}>
        {error && <NoCarga que="la línea de tiempo" reintenta={() => mutate()} />}
        {!data && !error && <Cargando filas={6} />}
        {data && !lista.length && <Vacio>Todavía no se ha contado nada.</Vacio>}
        <ol className="momentos">
          {momentos.map((m) => (
            <li key={m}>
              <Rombo />
              <div className="a-la-vez">
                {lista
                  .filter((s) => s.orden === m)
                  .map((s) => (
                    <Suceso
                      key={s.id}
                      suceso={s}
                      edita={esGM ? () => setEdita(s) : undefined}
                    />
                  ))}
              </div>
            </li>
          ))}
        </ol>
      </div>
      {edita && (
        <EditarSuceso
          suceso={edita === 'nuevo' ? undefined : edita}
          grupos={grupos}
          momento={Math.max(0, ...todos.map((s) => s.orden)) + 1}
          cierra={() => setEdita(null)}
        />
      )}
    </>
  )
}
