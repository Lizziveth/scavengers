import { useState } from 'react'
import { useLocation, useNavigate } from 'react-router'
import { sinTildes } from '../../lib/formulas/piezas.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import { useBuscado, useDePocoEnPoco, useNota } from '../../lib/notas.ts'
import { NUEVAS, usePanel, type EnPanel } from '../../lib/panel.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { DadosPorNivel } from '../../panel/DadosPorNivel.tsx'
import { EditarDeWiki } from '../../panel/editores/EditarDeWiki.tsx'
import { FilaDePagina } from '../../panel/FilaDePagina.tsx'
import { PegarDeExcel } from '../../panel/PegarDeExcel.tsx'
import { TiposDelPanel } from '../../panel/TiposDelPanel.tsx'
import { Boton } from '../../piezas/Boton.tsx'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Rombo } from '../../piezas/Rombo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { Ventana } from '../../piezas/Ventana.tsx'
import './PanelMecanicas.css'
const CATEGORIAS = [
  ...NUEVAS.map(([, , categoria]) => categoria),
  'Elementos',
  'Portadas',
]
type Edita = (cual: string) => void
/** Lo que los jugadores ven como ??? en el árbol */
function Ocultas({ paginas, edita }: { paginas: EnPanel[]; edita: Edita }) {
  const { data: origenes = [] } = useClasesYRazas()
  const suyo = (id: number) => origenes.find((o) => o.id === id)
  const filas = paginas.flatMap((p) => {
    if (p.tabla !== 'origenes' || !p.oculta) return []
    const o = suyo(p.id)
    const padre = o?.padre_id && suyo(o.padre_id)?.nombre
    return [{ p, de: `${padre || p.categoria}, nivel ${o?.nivel ?? '[n]'}` }]
  })
  return (
    <section className="evoluciones-ocultas f-superficie">
      <Fila reparte="space-between" g={16} style={{ flexWrap: 'wrap' }}>
        <Columna g={4}>
          <h2 className="t-titulo-medio">Evoluciones ocultas</h2>
          <p className="suave">
            Mientras el interruptor está apagado, los jugadores ven “???” en el árbol.
          </p>
        </Columna>
        <Fila g={16}>
          <span className="t-dato suave">Así la ven</span>
          <span className="nodo oculta">
            <Rombo color="var(--debuff)" />
            ???
          </span>
        </Fila>
      </Fila>
      <div>
        {filas.map(({ p, de }) => (
          <FilaDePagina key={p.id} pagina={p} secreta={de} edita={edita} />
        ))}
        {!filas.length && <Vacio>No hay ninguna evolución oculta.</Vacio>}
      </div>
    </section>
  )
}
function QueAnades({ elige, cierra }: { elige: Edita; cierra: () => void }) {
  return (
    <Ventana titulo="Nueva página" cierra={cierra} ancho={464}>
      <div className="mitades">
        {NUEVAS.map(([cual, nombre]) => (
          <Boton key={cual} ancho onClick={() => elige(`nueva-${cual}`)}>
            {nombre}
          </Boton>
        ))}
      </div>
    </Ventana>
  )
}
export default function PanelMecanicas() {
  const { data, error, mutate } = usePanel()
  const [categoria, eligeCategoria] = useNota('categoria')
  const [editando, edita] = useNota('editar')
  const [buscado, busca] = useBuscado()
  const [eligiendo, setEligiendo] = useState(false)
  const [pegando, setPegando] = useState(false)
  const { state } = useLocation()
  const ir = useNavigate()
  const palabras = sinTildes(buscado)
  const paginas = (data ?? []).filter(
    (p) =>
      (!categoria || p.categoria === categoria) &&
      sinTildes(p.nombre).includes(palabras) &&
      !(p.tabla === 'origenes' && p.oculta),
  )
  const { vistas, mas } = useDePocoEnPoco(paginas, 40, categoria + palabras)
  const suya = NUEVAS.find(([, , suCategoria]) => suCategoria === categoria)
  // Si se vino desde una página de la wiki, al cerrar se vuelve a ella
  const cierra = () => (state?.desde ? ir(state.desde) : edita(''))
  const abre = (cual: string) => {
    setEligiendo(false)
    edita(cual)
  }
  return (
    <>
      <Cabecera alto={280}>
        <TituloDePagina titulo="Mecánicas">
          <Fila
            g={16}
            alinea="flex-end"
            className="filtros-del-panel con-categoria"
            style={{ flexWrap: 'wrap' }}
          >
            <Selector
              etiqueta="Categoría"
              vacio="Todas"
              opciones={CATEGORIAS}
              value={categoria}
              onChange={(e) => eligeCategoria(e.target.value)}
            />
            <Boton onClick={() => setPegando(true)}>Pegar desde Excel</Boton>
            <Boton
              tipo="primario"
              onClick={() => (suya ? abre(`nueva-${suya[0]}`) : setEligiendo(true))}
            >
              + Nueva página
            </Boton>
          </Fila>
        </TituloDePagina>
      </Cabecera>
      <Columna g={56} className="margen" style={{ paddingTop: 56 }}>
        <Ocultas paginas={data ?? []} edita={edita} />
        <Columna g={16}>
          <Fila
            reparte="space-between"
            alinea="baseline"
            style={{ flexWrap: 'wrap', gap: '4px 16px' }}
          >
            <h2 className="t-titulo-medio">Páginas</h2>
            <span className="t-dato suave">
              Con el interruptor encendido, la ven los jugadores
            </span>
          </Fila>
          <Busqueda
            valor={buscado}
            cambia={busca}
            texto="Buscar una página"
            ancho={416}
          />
          {error && <NoCarga que="las páginas" reintenta={() => mutate()} />}
          {!data && !error && <Cargando filas={6} />}
          <div>
            {vistas.map((p) => (
              <FilaDePagina key={`${p.tabla}-${p.id}`} pagina={p} edita={edita} />
            ))}
            {data && !paginas.length && <Vacio>No hay ninguna así.</Vacio>}
          </div>
          <CargarMas
            vistas={vistas.length}
            total={paginas.length}
            que="páginas"
            mas={mas}
          />
        </Columna>
        <DadosPorNivel />
        <TiposDelPanel />
      </Columna>
      {eligiendo && <QueAnades elige={abre} cierra={() => setEligiendo(false)} />}
      {pegando && <PegarDeExcel cierra={() => setPegando(false)} />}
      {editando && <EditarDeWiki key={editando} cual={editando} cierra={cierra} />}
    </>
  )
}
