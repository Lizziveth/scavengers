import { Link } from 'react-router'
import { Ranura } from '../../hoja/Puesto.tsx'
import { useConjuntos } from '../../lib/hoja/conjuntos.ts'
import { bonosDe, nombreEntero } from '../../lib/mecanicas/objeto.ts'
import { useObjetosDeWiki } from '../../lib/mecanicas/pedir.ts'
import type { ObjetoDeWiki } from '../../lib/mecanicas/tipos.ts'
import { useDePocoEnPoco, useNota } from '../../lib/notas.ts'
import { sinMarcas } from '../../lib/texto.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { HuecoDeObjeto } from '../../mecanicas/HuecoDeObjeto.tsx'
import { SuConjunto } from '../../mecanicas/SuConjunto.tsx'
import { Fila } from '../../piezas/Caja.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Bono } from '../../piezas/Etiqueta.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import './Objetos.css'
function FilaDeObjeto({ objeto: o }: { objeto: ObjetoDeWiki }) {
  const bonos = bonosDe(o)
  return (
    <Link to={o.slug} className="fila-de-objeto">
      <HuecoDeObjeto objeto={o} />
      <span className="datos">
        <b className="t-subtitulo">{nombreEntero(o)}</b>
        <span className="t-dato suave">{o.puesto ?? 'No se equipa'}</span>
        <span className="bonos-y-cartas">
          {bonos.map(([sigla, n]) => (
            <Bono key={sigla} nombre={sigla} valor={n} />
          ))}
          {Array.from({ length: o.ranuras }, (_, i) => (
            <Ranura key={i} carta={null} />
          ))}
          {!bonos.length && (
            <span className="suave">
              {sinMarcas(o.efecto ?? '') || `[efecto y bonos de ${o.nombre}]`}
            </span>
          )}
        </span>
      </span>
    </Link>
  )
}
export default function Objetos() {
  const { data: todos, error, mutate } = useObjetosDeWiki()
  const [tipo, eligeTipo] = useNota('tipo')
  const [bono, eligeBono] = useNota('bono')
  const [set, eligeSet] = useNota('set')
  const { data: sets = [] } = useConjuntos()
  const puestos = [...new Set(todos?.flatMap((o) => o.puesto ?? []))].sort()
  const siglas = [...new Set(todos?.flatMap((o) => bonosDe(o).map(([b]) => b)))]
  const lista = (todos ?? []).filter(
    (o) =>
      (!tipo || o.puesto === tipo) &&
      (!set || o.conjunto === set) &&
      (!bono || bonosDe(o).some(([b]) => b === bono)),
  )
  const { vistas, mas } = useDePocoEnPoco(lista, 20, `${tipo} ${bono} ${set}`)
  return (
    <>
      <Cabecera alto={336}>
        <TituloDePagina titulo="Objetos" recuento={todos && `${todos.length} entradas`}>
          <Fila g={16} className="filtros-de-objetos">
            <Selector
              etiqueta="Tipo"
              vacio="Todos los tipos"
              opciones={puestos}
              value={tipo}
              onChange={(e) => eligeTipo(e.target.value)}
            />
            <Selector
              etiqueta="Bono"
              vacio="Cualquier bono"
              opciones={siglas}
              value={bono}
              onChange={(e) => eligeBono(e.target.value)}
            />
            <Selector
              etiqueta="Set"
              vacio="Todos los sets"
              opciones={sets.map((c) => c.nombre)}
              value={set}
              onChange={(e) => eligeSet(e.target.value)}
            />
          </Fila>
        </TituloDePagina>
      </Cabecera>
      <div className="margen">
        {error && <NoCarga que="los objetos" reintenta={() => mutate()} />}
        {!todos && !error && <Cargando filas={6} />}
        {set && (
          <div style={{ padding: '40px 0 72px' }}>
            <SuConjunto nombre={set} />
          </div>
        )}
        {todos && !lista.length && !set && (
          <div style={{ paddingTop: 40 }}>
            <Vacio>Ningún objeto cumple todo eso.</Vacio>
          </div>
        )}
        <div className="objetos-de-wiki">
          {vistas.map((o) => (
            <FilaDeObjeto key={o.id} objeto={o} />
          ))}
        </div>
        {lista.length > 20 && (
          <CargarMas
            vistas={vistas.length}
            total={lista.length}
            que="objetos"
            mas={mas}
          />
        )}
      </div>
    </>
  )
}
