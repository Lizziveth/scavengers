import { Link } from 'react-router'
import { Retrato } from '../../hoja/Retrato.tsx'
import { usePersonajes, type EnLista } from '../../lib/hoja/lista.ts'
import { useNota } from '../../lib/notas.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { CuentasDelGrupo } from '../../panel/CuentasDelGrupo.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import './PanelPersonajes.css'
const ESTADOS = [
  ['activos', 'Activos'],
  ['ocultos', 'Ocultos'],
  ['retirados', 'Retirados'],
  ['todos', 'Todos'],
] as const
const estaEn: Record<string, (p: EnLista) => boolean> = {
  activos: (p) => !p.oculta && !p.ajustes.retirado,
  ocultos: (p) => p.oculta,
  retirados: (p) => !!p.ajustes.retirado,
  todos: () => true,
}
const suyos = (p: EnLista, tipo: string) =>
  p.origenes
    .filter((o) => o.origen.tipo === tipo)
    .map((o) => o.origen.nombre)
    .join(', ') || `[${tipo}]`
function FilaDePersonaje({ personaje: p }: { personaje: EnLista }) {
  const quien = p.perfil?.nombre ?? (p.es_npc ? 'NPC del GM' : '[jugador]')
  return (
    <div className="fila-de-personaje">
      <Retrato imagen={p.imagen} nombre="" ancho={40} alto={48} />
      <b className="t-boton">{p.nombre}</b>
      <span className="suave jugador">{quien}</span>
      <span className="suave clases">{suyos(p, 'clase')}</span>
      <span className="suave raza">{suyos(p, 'raza')}</span>
      <span className="t-dato nivel">Nivel {p.nivel}</span>
      <Link
        className="accion"
        to={`/personajes/${p.slug}`}
        aria-label={`Ver ${p.nombre}`}
      >
        Ver
      </Link>
      <Link
        className="accion"
        to={`/personajes/${p.slug}?editar`}
        aria-label={`Editar hoja de ${p.nombre}`}
      >
        Editar hoja
      </Link>
    </div>
  )
}
export default function PanelPersonajes() {
  const { data, error, mutate } = usePersonajes()
  const [jugador, eligeJugador] = useNota('jugador')
  const [estado, eligeEstado] = useNota('estado')
  const todos = data ?? []
  const jugadores = [...new Set(todos.flatMap((p) => p.perfil?.nombre ?? []))].sort()
  const vistos = todos.filter(
    (p) =>
      (!jugador || p.perfil?.nombre === jugador) &&
      (estaEn[estado] ?? estaEn.activos)(p),
  )
  return (
    <>
      <Cabecera alto={280}>
        <TituloDePagina titulo="Personajes">
          <Fila g={16} className="filtros-del-panel">
            <Selector
              etiqueta="Jugador"
              vacio="Todos"
              opciones={jugadores}
              value={jugador}
              onChange={(e) => eligeJugador(e.target.value)}
            />
            <Selector
              etiqueta="Estado"
              opciones={ESTADOS}
              value={estado || 'activos'}
              onChange={(e) =>
                eligeEstado(e.target.value === 'activos' ? '' : e.target.value)
              }
            />
          </Fila>
        </TituloDePagina>
      </Cabecera>
      <Columna g={72} className="margen" style={{ paddingTop: 40 }}>
        <div>
          <div className="fila-de-personaje encabezados t-dato suave">
            <i />
            <b>Personaje</b>
            <span className="jugador">Jugador</span>
            <span className="clases">Clases</span>
            <span className="raza">Raza</span>
            <span className="nivel">Nivel</span>
          </div>
          {error && <NoCarga que="los personajes" reintenta={() => mutate()} />}
          {!data && !error && <Cargando filas={7} />}
          {data && !vistos.length && <Vacio>No hay ninguno así.</Vacio>}
          {vistos.map((p) => (
            <FilaDePersonaje key={p.id} personaje={p} />
          ))}
        </div>
        <CuentasDelGrupo personajes={todos} />
      </Columna>
    </>
  )
}
