import { useState } from 'react'
import { Link } from 'react-router'
import { Apartado, ListaDeTextos } from '../hoja/Apartado.tsx'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { Retrato } from '../hoja/Retrato.tsx'
import { EditarGrupo } from '../hoja/ventanas/EditarGrupo.tsx'
import { EditarTexto } from '../hoja/ventanas/EditarTexto.tsx'
import { useEdicion } from '../lib/ancho.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { usePersonajes } from '../lib/hoja/lista.ts'
import {
  deClase,
  estaEn,
  ESTADOS,
  useTextos,
  yCuantosMas,
  type Clase,
  type Estado,
  type TextoDeHoja,
} from '../lib/hoja/textos.ts'
import type { Grupo, Hoja } from '../lib/hoja/tipos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { Filtros } from '../piezas/Filtro.tsx'
import { Pulsable } from '../piezas/Pulsable.tsx'
import './Social.css'
type PropsGrupo = { hoja: Hoja; grupo: Grupo; edita?: () => void }
function SuGrupo({ hoja, grupo: g, edita }: PropsGrupo) {
  const { data: personajes = [] } = usePersonajes()
  return (
    <section className="su-grupo">
      <Fila g={16} alinea="baseline" style={{ flexWrap: 'wrap' }}>
        <h2 className="t-titulo-medio">{g.nombre}</h2>
        <span className="suave">{yCuantosMas(hoja, g.quienes.length)}</span>
        {edita && <Accion onClick={edita}>Editar grupo</Accion>}
      </Fila>
      <div className="integrantes-y-objetivo">
        <ul className="integrantes">
          {g.quienes.map((q) => {
            const suyo = personajes.find((p) => p.slug === q.slug)
            return (
              <li key={q.nombre}>
                <Retrato
                  imagen={suyo?.imagen ?? null}
                  nombre=""
                  ancho={200}
                  alto={254}
                />
                <b className="t-subtitulo">
                  {suyo ? (
                    <Link to={`/personajes/${suyo.slug}`}>{q.nombre}</Link>
                  ) : (
                    q.nombre
                  )}
                </b>
                <span className="t-dato suave">{q.texto}</span>
              </li>
            )
          })}
        </ul>
        {(g.objetivo || g.detalle) && (
          <Columna g={12} className="objetivo-del-grupo">
            <h3 className="t-subtitulo">Objetivo del grupo</h3>
            <p>{g.objetivo}</p>
            {g.detalle && <p className="suave">{g.detalle}</p>}
          </Columna>
        )}
      </div>
    </section>
  )
}
type PropsObjetivos = { lista: TextoDeHoja[]; edita?: (t: TextoDeHoja) => void }
function Objetivos({ lista, edita }: PropsObjetivos) {
  const [elegido, elige] = useState<Estado | 'todos'>('curso')
  if (!lista.length) return <p className="suave">[objetivos]</p>
  const cuantos = (estado: Estado) => lista.filter((t) => estaEn(t, estado)).length
  const vistos = elegido === 'todos' ? lista : lista.filter((t) => estaEn(t, elegido))
  return (
    <>
      <Filtros
        nombre="Estado"
        opciones={{
          curso: `${ESTADOS.curso[1]}, ${cuantos('curso')}`,
          cumplido: `${ESTADOS.cumplido[1]}, ${cuantos('cumplido')}`,
          fallido: `${ESTADOS.fallido[1]}, ${cuantos('fallido')}`,
          todos: `Todos, ${lista.length}`,
        }}
        elegido={elegido}
        elige={elige}
      />
      <div>
        {vistos.map((t) => {
          const { estado, clase = 'Objetivo' } = t.datos
          return (
            <Pulsable
              key={t.id}
              className="fila-de-objetivo"
              nombre={`Editar ${t.titulo}`}
              edita={edita && (() => edita(t))}
            >
              <b className="t-boton">{t.titulo}</b>
              <span className="t-dato suave">{clase}</span>
              <span>
                <Badge tono={estado === 'curso' ? 'laton' : 'neutro'}>
                  {estado ? ESTADOS[estado][0] : '[estado]'}
                </Badge>
              </span>
            </Pulsable>
          )
        })}
        {!vistos.length && <p className="suave">Ninguno.</p>}
      </div>
    </>
  )
}
export default function Social() {
  const hoja = useHojaActual()
  const puede = useEdicion(hoja.dueno)
  const { data: textos, error, mutate } = useTextos(hoja.id)
  const [editando, setEditando] = useState<{ clase: Clase; texto?: TextoDeHoja }>()
  const [conGrupo, setConGrupo] = useState(false)
  const { grupo } = hoja.ajustes
  const de = (clase: Clase) => {
    const lista = deClase(textos ?? [], clase)
    return {
      lista,
      edita: puede ? (texto: TextoDeHoja) => setEditando({ clase, texto }) : undefined,
    }
  }
  const anade = (clase: Clase) => (puede ? () => setEditando({ clase }) : undefined)
  const siguiente = Math.max(0, ...(textos ?? []).map((t) => t.orden)) + 1
  return (
    <div className="margen">
      <title>{`${hoja.nombre}, social, Scavengers`}</title>
      <CabeceraCompacta hoja={hoja} fondo={grupo ? 344 : 144} />
      {grupo && (
        <SuGrupo
          hoja={hoja}
          grupo={grupo}
          edita={puede ? () => setConGrupo(true) : undefined}
        />
      )}
      {error && (
        <div style={{ paddingTop: 72 }}>
          <NoCarga que="las relaciones" reintenta={() => mutate()} />
        </div>
      )}
      {!textos && !error && (
        <div style={{ paddingTop: 72 }}>
          <Cargando filas={8} />
        </div>
      )}
      {textos && (
        <div className="cuerpo-social">
          <Columna g={56}>
            {!grupo && puede && (
              <Apartado titulo="Grupo" anade={() => setConGrupo(true)}>
                <p className="suave">[con quién viaja]</p>
              </Apartado>
            )}
            <Apartado titulo="Objetivos y misiones" g={16} anade={anade('objetivo')}>
              <Objetivos {...de('objetivo')} />
            </Apartado>
            <Apartado titulo="Combates" g={16} anade={anade('combate')}>
              <ListaDeTextos {...de('combate')} que="combates" hasta={8} enColumnas />
            </Apartado>
            <Apartado titulo="Aliados y conocidos" g={16} anade={anade('aliado')}>
              <ListaDeTextos {...de('aliado')} que="aliados" hasta={10} enColumnas />
            </Apartado>
          </Columna>
          <Columna g={40}>
            <Apartado titulo="Pareja" anade={anade('pareja')}>
              <ListaDeTextos {...de('pareja')} que="pareja" />
            </Apartado>
            <Apartado titulo="Familia" anade={anade('familia')}>
              <ListaDeTextos {...de('familia')} que="familia" falta="[parentesco]" />
            </Apartado>
            <Apartado titulo="Enemigos" anade={anade('enemigo')}>
              <ListaDeTextos {...de('enemigo')} que="enemigos" />
            </Apartado>
            <Apartado titulo="Sellos y maldiciones" anade={anade('sello')}>
              <ListaDeTextos {...de('sello')} que="sellos" />
            </Apartado>
            <Apartado titulo="Lugares conocidos" anade={anade('lugar')}>
              <ListaDeTextos {...de('lugar')} que="lugares" hasta={6} />
            </Apartado>
          </Columna>
        </div>
      )}
      {editando && (
        <EditarTexto
          hoja={hoja}
          {...editando}
          orden={siguiente}
          cierra={() => setEditando(undefined)}
        />
      )}
      {conGrupo && <EditarGrupo hoja={hoja} cierra={() => setConGrupo(false)} />}
    </div>
  )
}
