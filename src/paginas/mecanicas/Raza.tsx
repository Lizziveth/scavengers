import { Link, useParams } from 'react-router'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { letraDelNombre } from '../../lib/mecanicas/nombre.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import { usePonImagen } from '../../lib/mecanicas/ponImagen.ts'
import { fichaDe } from '../../lib/mecanicas/raza.ts'
import type { OrigenEntero } from '../../lib/mecanicas/tipos.ts'
import { Escenario } from '../../marco/TituloDePagina.tsx'
import { DeSuClase } from '../../mecanicas/DeSuClase.tsx'
import { Imagen } from '../../mecanicas/Imagen.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Vuelta } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import NoExiste from '../NoExiste.tsx'
import './Raza.css'
/** Mara Vogel, la última quincy que queda en su familia */
function QuienLaRepresenta({ raza }: { raza: OrigenEntero }) {
  const { data: personajes = [] } = usePersonajes()
  const quien = personajes.find((p) => p.slug === raza.ficha.personaje)
  if (!quien) return null
  return (
    <p className="t-dato suave quien-la-representa">
      <Link to={`/personajes/${quien.slug}`}>{quien.nombre}</Link>
      {raza.ficha.nota && `, ${raza.ficha.nota}`}
    </p>
  )
}
function Portada({ raza: r }: { raza: OrigenEntero }) {
  const ponImagen = usePonImagen('origenes')
  const texto = r.ficha.historia ?? r.descripcion ?? '[descripción de la raza]'
  return (
    <section className={r.imagen ? 'portada-de-raza a-sangre' : 'portada-de-raza'}>
      {r.imagen ? (
        <div className="imagen-a-sangre">
          <img src={r.imagen} alt="" />
          <i className="fundido-derecha" />
          <i className="fundido-abajo" />
        </div>
      ) : (
        <Escenario alto={560} />
      )}
      <div className="margen">
        <div className="relato-de-raza">
          <Vuelta a="/mecanicas/razas" edita={`origenes-${r.id}`}>
            Razas
          </Vuelta>
          <h1 className={letraDelNombre(r.nombre, r.imagen ? 7 : 5)}>{r.nombre}</h1>
          <Prosa relato capital>
            {texto}
          </Prosa>
        </div>
        {!r.imagen && (
          <Imagen
            imagen={null}
            estilo={{ width: 411, height: 616 }}
            sube={ponImagen?.(r.id)}
          />
        )}
        {r.imagen && <QuienLaRepresenta raza={r} />}
      </div>
    </section>
  )
}
function Subrazas({ lista }: { lista: [nombre: string, texto: string][] }) {
  return (
    <Columna g={16} llena>
      <Fila g={16} alinea="baseline">
        <h2 className="t-titulo-medio">Subrazas</h2>
        <span className="suave">{lista.length}</span>
      </Fila>
      <div className="subrazas">
        {lista.map(([nombre, texto]) => (
          <div key={nombre}>
            <h3 className="t-subtitulo">{nombre}</h3>
            <p className="suave">{texto || '[descripción]'}</p>
          </div>
        ))}
      </div>
    </Columna>
  )
}
function Ficha({ raza }: { raza: OrigenEntero }) {
  return (
    <aside className="ficha-de-raza f-superficie">
      <h2 className="t-subtitulo">Ficha</h2>
      <Columna g={12}>
        {fichaDe(raza).map(([nombre, valor]) => (
          <Dato key={nombre} nombre={nombre}>
            {valor}
          </Dato>
        ))}
      </Columna>
    </aside>
  )
}
export default function Raza() {
  const { slug } = useParams()
  const { data, error, mutate } = useClasesYRazas()
  const r = data?.find((o) => o.tipo === 'raza' && o.slug === slug)
  if (data && !r) return <NoExiste />
  if (!r) {
    return (
      <div className="margen" style={{ paddingTop: 40 }}>
        <Escenario alto={560} />
        {error ? (
          <NoCarga que="las razas" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </div>
    )
  }
  const { subrazas = [] } = r.ficha
  const suClase = <DeSuClase key={r.id} id={r.id} nombre={r.nombre} />
  return (
    <>
      <title>{`${r.nombre}, Scavengers`}</title>
      <Portada raza={r} />
      <Columna g={72} className="margen" style={{ paddingTop: 72 }}>
        {subrazas.length > 0 ? (
          <>
            <div className="con-ficha">
              <Subrazas lista={subrazas} />
              <Ficha raza={r} />
            </div>
            {suClase}
          </>
        ) : (
          <div className="con-ficha">
            <Ficha raza={r} />
            {suClase}
          </div>
        )}
      </Columna>
    </>
  )
}
