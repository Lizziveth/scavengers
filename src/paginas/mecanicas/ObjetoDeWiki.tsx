import { Link, useParams } from 'react-router'
import { Retrato } from '../../hoja/Retrato.tsx'
import { useCreadaEn } from '../../lib/hoja/lista.ts'
import { letraDelNombre } from '../../lib/mecanicas/nombre.ts'
import { bonosDe } from '../../lib/mecanicas/objeto.ts'
import { useObjetosDeWiki, useQuienLoLleva } from '../../lib/mecanicas/pedir.ts'
import { usePonImagen } from '../../lib/mecanicas/ponImagen.ts'
import type { ObjetoDeWiki as Objeto } from '../../lib/mecanicas/tipos.ts'
import { Escenario } from '../../marco/TituloDePagina.tsx'
import { HuecoDeObjeto } from '../../mecanicas/HuecoDeObjeto.tsx'
import { SuConjunto } from '../../mecanicas/SuConjunto.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Vuelta } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import NoExiste from '../NoExiste.tsx'
import './ObjetoDeWiki.css'
import './Raza.css'
function Portada({ objeto: o }: { objeto: Objeto }) {
  const ponImagen = usePonImagen('objetos')
  const escena = !!o.imagen && !o.sobresale
  return (
    <section className={escena ? 'portada-de-objeto con-escena' : 'portada-de-objeto'}>
      {escena ? (
        <div className="escena">
          <img src={o.imagen ?? ''} alt="" />
          <i className="fundido-abajo" />
        </div>
      ) : (
        <Escenario alto={560} />
      )}
      <div className="margen">
        <span className="volver">
          <Vuelta a="/mecanicas/objetos" edita={`objetos-${o.id}`}>
            Objetos
          </Vuelta>
        </span>
        <h1 className={letraDelNombre(o.nombre, escena ? 11 : 7)}>{o.nombre}</h1>
        {o.subtitulo && <p className="t-lore">{o.subtitulo}</p>}
        {!escena && !o.imagen && ponImagen && (
          <SubeImagen
            arco={false}
            alSubir={ponImagen(o.id)}
            estilo={{ width: 411, height: 411 }}
          />
        )}
        {!escena && (o.imagen || !ponImagen) && <HuecoDeObjeto objeto={o} />}
      </div>
    </section>
  )
}
function QuienLoLleva({ objeto }: { objeto: number }) {
  const { data = [] } = useQuienLoLleva(objeto)
  // Alguien puede llevar dos iguales: sale una vez
  const quienes = new Map(data.map(({ personaje: p }) => [p.slug, p]))
  return (
    <Columna g={8}>
      <h2 className="t-titulo-medio">Quién lo lleva</h2>
      {!quienes.size && <p className="suave">Nadie, por ahora.</p>}
      {[...quienes.values()].map((p) => (
        <Fila key={p.slug} g={24} style={{ paddingTop: 8 }}>
          <Retrato imagen={p.imagen} nombre="" ancho={72} alto={96} />
          <Columna alinea="flex-start">
            <b className="t-boton">{p.nombre}</b>
            <span className="t-dato suave">
              {p.titulo ?? '[título]'}, nivel {p.nivel}
            </span>
            <Link className="accion" to={`/personajes/${p.slug}/inventario`}>
              Ver su inventario
            </Link>
          </Columna>
        </Fila>
      ))}
    </Columna>
  )
}
function Ficha({ objeto: o }: { objeto: Objeto }) {
  const bonos = bonosDe(o).map(([sigla, n]) => `${sigla} ${n}`)
  const autor = useCreadaEn(o.creada_en)
  return (
    <aside className="ficha-de-raza de-objeto f-superficie">
      <h2 className="t-subtitulo">Ficha</h2>
      <Columna g={12}>
        <Dato nombre="Tipo">{o.puesto ?? 'No se equipa'}</Dato>
        <Dato nombre="Set">{o.conjunto ?? '[set]'}</Dato>
        {bonos.length < 3 && (
          <Dato nombre="Bonos">{bonos.join(', ') || '[bonos]'}</Dato>
        )}
        {bonos.length >= 3 && (
          <Dato nombre="Bonos" largo>
            {bonos.join(', ')}
          </Dato>
        )}
        <Dato nombre="Ranuras de carta">{o.ranuras || '[n.º]'}</Dato>
        {autor && <Dato nombre="De la hoja de">{autor}</Dato>}
      </Columna>
    </aside>
  )
}
export default function ObjetoDeWiki() {
  const { slug } = useParams()
  const { data, error, mutate } = useObjetosDeWiki()
  const o = data?.find((x) => x.slug === slug)
  if (data && !o) return <NoExiste />
  if (!o) {
    return (
      <div className="margen" style={{ paddingTop: 40 }}>
        {error ? (
          <NoCarga que="los objetos" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </div>
    )
  }
  return (
    <>
      <title>{`${o.nombre}, Scavengers`}</title>
      <Portada objeto={o} />
      <div className="margen con-ficha del-objeto">
        <Columna g={48}>
          <Columna g={8}>
            <h2 className="t-titulo-medio">Efecto</h2>
            <div className="suave">
              <Prosa>{o.efecto || `[efecto de ${o.nombre}]`}</Prosa>
            </div>
          </Columna>
          {o.conjunto && <SuConjunto nombre={o.conjunto} />}
          <Columna g={8}>
            <h2 className="t-titulo-medio">Historia</h2>
            <div style={{ maxWidth: 600 }}>
              <Prosa relato>{o.historia || `[historia de ${o.nombre}]`}</Prosa>
            </div>
          </Columna>
          <QuienLoLleva objeto={o.id} />
        </Columna>
        <Ficha objeto={o} />
      </div>
    </>
  )
}
