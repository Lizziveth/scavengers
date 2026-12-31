import { useState } from 'react'
import { Link, useParams } from 'react-router'
import { EditarSesion } from '../../historia/EditarSesion.tsx'
import { Retrato } from '../../hoja/Retrato.tsx'
import { fechaLarga } from '../../lib/fecha.ts'
import { useSesiones } from '../../lib/historia/pedir.ts'
import type { Sesion as Datos } from '../../lib/historia/tipos.ts'
import { clasesDe, usePersonajes } from '../../lib/hoja/lista.ts'
import { useQuien } from '../../lib/quien.ts'
import { Escenario } from '../../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion, EnlaceRosa, Vuelta } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import NoExiste from '../NoExiste.tsx'
import './Sesion.css'
function Participaron({ quienes }: { quienes: number[] }) {
  const { data: personajes = [] } = usePersonajes()
  const jugaron = quienes.flatMap((id) => personajes.find((p) => p.id === id) ?? [])
  return (
    <aside className="participaron">
      <h2 className="t-subtitulo">Participaron</h2>
      {!jugaron.length && <p className="suave">[personajes]</p>}
      {jugaron.map((p) => (
        <Fila key={p.id} g={20}>
          <Retrato imagen={p.imagen} nombre="" ancho={64} alto={80} />
          <Columna>
            <Link className="t-boton" to={`/personajes/${p.slug}`}>
              {p.nombre}
            </Link>
            <span className="t-dato suave">{clasesDe(p)}</span>
          </Columna>
        </Fila>
      ))}
    </aside>
  )
}
type Props = { sesion: Datos; antes?: Datos; luego?: Datos }
function Contada({ sesion: s, antes, luego }: Props) {
  return (
    <article className="contada">
      <Prosa relato>{s.contenido || '[lo que pasó]'}</Prosa>
      {s.cambios.length > 0 && (
        <Columna g={16} style={{ paddingTop: 24 }}>
          <h2 className="t-subtitulo">Cambios pertinentes</h2>
          <Columna g={8}>
            {s.cambios.map(([quien, que], i) => (
              <Dato key={i} nombre={quien} largo={quien.length + que.length > 60}>
                {que || '[qué cambió]'}
              </Dato>
            ))}
          </Columna>
        </Columna>
      )}
      {(antes || luego) && (
        <nav className="otras-sesiones" aria-label="Otras sesiones">
          {antes ? (
            <Vuelta a={`/historia/sesiones/${antes.numero}`}>{antes.titulo}</Vuelta>
          ) : (
            <i />
          )}
          {luego && (
            <EnlaceRosa to={`/historia/sesiones/${luego.numero}`}>
              Siguiente: {luego.titulo}
            </EnlaceRosa>
          )}
        </nav>
      )}
    </article>
  )
}
export default function Sesion() {
  const numero = Number(useParams().numero)
  const { esGM } = useQuien()
  const { data: sesiones, error, mutate } = useSesiones()
  const [edita, setEdita] = useState(false)
  const i = sesiones?.findIndex((s) => s.numero === numero) ?? -1
  const s = sesiones?.[i]
  if (sesiones && !s) return <NoExiste />
  return (
    <>
      <Escenario alto={440} />
      <header className="margen cabecera-de-sesion">
        <Vuelta a="/historia/sesiones">Sesiones</Vuelta>
        {error && <NoCarga que="las sesiones" reintenta={() => mutate()} />}
        {!s && !error && <Cargando filas={5} />}
        {s && (
          <>
            <title>{`${s.titulo}, Scavengers`}</title>
            <h1 className="t-titulo">{s.titulo}</h1>
            <Fila g={16} style={{ flexWrap: 'wrap', rowGap: 4 }}>
              <p className="suave">
                Sesión {s.numero}, {fechaLarga(s.fecha)}, en {s.lugar ?? '[lugar]'}
              </p>
              {s.oculta && <Badge>Borrador</Badge>}
              {esGM && <Accion onClick={() => setEdita(true)}>Editar sesión</Accion>}
            </Fila>
          </>
        )}
      </header>
      {s && (
        <div className="margen cuerpo-de-sesion">
          <Participaron quienes={s.participan} />
          <Contada sesion={s} antes={sesiones[i + 1]} luego={sesiones[i - 1]} />
        </div>
      )}
      {s && edita && <EditarSesion sesion={s} cierra={() => setEdita(false)} />}
    </>
  )
}
