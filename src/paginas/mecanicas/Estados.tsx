import { Link } from 'react-router'
import { useDePocoEnPoco, useNota } from '../../lib/notas.ts'
import { usePaginas } from '../../lib/mecanicas/pedir.ts'
import { CATEGORIAS, type Pagina } from '../../lib/mecanicas/tipos.ts'
import { sinMarcas } from '../../lib/texto.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { FiltrosDeTipo } from '../../piezas/Habilidad.tsx'
import './Estados.css'
const TIPOS = Object.entries(CATEGORIAS).map(
  ([clave, [texto, gema]]): [string, string, typeof gema] => [clave, texto, gema],
)
function cuenta(lista: Pagina[]) {
  const n: Record<string, number> = {}
  for (const { categoria } of lista) {
    if (categoria) n[categoria] = (n[categoria] ?? 0) + 1
  }
  return n
}
function FilaDeEstado({ estado: e }: { estado: Pagina }) {
  const [texto, gema] = CATEGORIAS[e.categoria ?? 'debuff']
  return (
    <Link to={e.slug} className="fila-de-estado">
      <span className="nombre">
        <b className="t-boton">{e.nombre}</b>
        {e.nombre_en && <span className="t-dato suave">{e.nombre_en}</span>}
      </span>
      <span className="tipo">
        <Chip tipo={gema} texto={texto} />
      </span>
      <span className="efecto">{sinMarcas(e.resumen ?? '') || '[qué hace]'}</span>
      <span className="niveles t-dato">
        {e.niveles.length > 0 ? `${e.niveles.length} niveles` : '—'}
      </span>
    </Link>
  )
}
export default function Estados() {
  const { data: todos = [], error, isLoading, mutate } = usePaginas('estado')
  const [tipo, eligeTipo] = useNota('tipo')
  const lista = tipo ? todos.filter((e) => e.categoria === tipo) : todos
  const { vistas, mas } = useDePocoEnPoco(lista, 20, tipo)
  return (
    <>
      <Cabecera alto={392} g={32}>
        <TituloDePagina
          titulo="Estados alterados"
          recuento={todos.length ? `${todos.length} entradas` : undefined}
        />
        <FiltrosDeTipo
          tipos={TIPOS}
          cuentas={cuenta(todos)}
          elegido={tipo}
          elige={eligeTipo}
          apagados={!todos.length}
        />
      </Cabecera>
      <div className="margen" style={{ paddingTop: 40 }}>
        {error && <NoCarga que="los estados" reintenta={() => mutate()} />}
        {isLoading && <Cargando filas={8} />}
        {!error && !isLoading && !lista.length && (
          <Vacio>
            {tipo ? 'No hay ninguno de ese tipo.' : 'Todavía no hay ningún estado.'}
          </Vacio>
        )}
        {vistas.map((e) => (
          <FilaDeEstado key={e.id} estado={e} />
        ))}
        <CargarMas
          vistas={vistas.length}
          total={lista.length}
          que="estados"
          mas={mas}
        />
      </div>
    </>
  )
}
