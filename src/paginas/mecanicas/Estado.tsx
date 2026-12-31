import { useParams } from 'react-router'
import { romano } from '../../lib/mecanicas/romano.ts'
import { usePaginas } from '../../lib/mecanicas/pedir.ts'
import { CATEGORIAS, type Nivel } from '../../lib/mecanicas/tipos.ts'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Vuelta } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import { Texto } from '../../piezas/Texto.tsx'
import NoExiste from '../NoExiste.tsx'
import './Estado.css'
function Niveles({ niveles, color }: { niveles: Nivel[]; color: string }) {
  return (
    <ol className="placa niveles-de-estado f-superficie">
      {niveles.map((n, i) => (
        <li key={i}>
          <i
            style={{
              width: `${((i + 1) / niveles.length) * 100}%`,
              background: `color-mix(in srgb, var(--${color}) 14%, transparent)`,
            }}
          />
          <span className="t-subtitulo laton">{romano(i + 1)}</span>
          <p>
            <Texto>{n.texto || '[qué hace]'}</Texto>
          </p>
          <b className="t-numero">{n.valor ?? '[n]'}</b>
        </li>
      ))}
    </ol>
  )
}
export default function Estado() {
  const { slug } = useParams()
  const { data, error, mutate } = usePaginas('estado')
  const e = data?.find((x) => x.slug === slug)
  if (data && !e) return <NoExiste />
  if (!e) {
    return (
      <Cabecera alto={488} arriba={24}>
        {error ? (
          <NoCarga que="los estados" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </Cabecera>
    )
  }
  const [texto, gema] = CATEGORIAS[e.categoria ?? 'debuff']
  return (
    <>
      <title>{`${e.nombre}, Scavengers`}</title>
      <Cabecera alto={488} arriba={24} g={16}>
        <Vuelta a="/mecanicas/estados" edita={`paginas-${e.id}`}>
          Estados alterados
        </Vuelta>
        <div className="nombre-y-resumen">
          <Columna g={8} style={{ paddingLeft: 4 }}>
            <h1 className="t-nombre">{e.nombre}</h1>
            <Fila g={16} style={{ flexWrap: 'wrap' }}>
              {e.nombre_en && <span className="t-lore suave">{e.nombre_en}</span>}
              <Chip tipo={gema} texto={texto} />
              {e.niveles.length > 0 && (
                <span className="t-dato suave">{e.niveles.length} niveles</span>
              )}
            </Fila>
          </Columna>
          <p className="t-lore">
            <Texto>{e.resumen || '[qué hace]'}</Texto>
          </p>
        </div>
      </Cabecera>
      <div className="margen">
        {e.niveles.length > 0 && <Niveles niveles={e.niveles} color={gema} />}
        {e.contenido && (
          <div className="mas-del-estado">
            <Prosa>{e.contenido}</Prosa>
          </div>
        )}
      </div>
    </>
  )
}
