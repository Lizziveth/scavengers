import { porEvolucion } from '../../lib/hoja/naturales.ts'
import { SIGLAS } from '../../lib/hoja/tipos.ts'
import { enDos } from '../../lib/mecanicas/letras.ts'
import {
  useClasesYRazas,
  useFitsDeWiki,
  usePaginas,
} from '../../lib/mecanicas/pedir.ts'
import type { FitDeWiki } from '../../lib/mecanicas/tipos.ts'
import { useNota } from '../../lib/notas.ts'
import { sinMarcas } from '../../lib/texto.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { FilaDeFit, Peso } from '../../piezas/FilaDeFit.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
import './FitsDeWiki.css'
const GRUPOS = {
  estadistica: ['De estadística', 'Con 100 puntos de nivel o un 20 natural'],
  origen: ['De clase y raza', 'Vienen con la clase o la raza'],
  natural: ['Naturales', 'Cuestan su peso, sin necesitar el anterior'],
} as const
type Grupo = keyof typeof GRUPOS
const FILTROS = {
  todos: 'Todos',
  estadistica: 'De estadística',
  origen: 'De clase y raza',
  natural: 'Naturales',
}
const suGrupo = (f: FitDeWiki): Grupo =>
  f.tipo === 'clase' || f.tipo === 'raza' ? 'origen' : f.tipo
/** STR, AGI, DEX… Los que no tienen estadística, al final */
const suStat = (f: FitDeWiki) => (f.stat ? SIGLAS.indexOf(f.stat) : SIGLAS.length)
type Props = { grupo: Grupo; fits: FitDeWiki[]; enDosColumnas: boolean }
function Lista({ grupo, fits, enDosColumnas }: Props) {
  const [titulo, nota] = GRUPOS[grupo]
  const [buscado] = useNota('q')
  const { data: origenes = [] } = useClasesYRazas()
  const delGrupo = fits.filter((f) => suGrupo(f) === grupo)
  const suyos =
    grupo === 'natural'
      ? porEvolucion(delGrupo)
      : delGrupo.sort(
          (a, b) => suStat(a) - suStat(b) || a.nombre.localeCompare(b.nombre, 'es'),
        )
  const deQuien = (f: FitDeWiki) => {
    const suyo = origenes.find((o) => o.id === f.origen_id)?.nombre
    return suyo && f.elemento ? `${suyo}, ${f.elemento}` : suyo
  }
  return (
    <Columna g={16}>
      <Fila reparte="space-between" style={{ flexWrap: 'wrap', gap: '4px 16px' }}>
        <h2 className="t-titulo-medio">{titulo}</h2>
        <span className="t-dato suave">{nota}</span>
      </Fila>
      <div className={enDosColumnas ? 'dos-de-fits' : undefined}>
        {(enDosColumnas ? enDos(suyos) : [suyos]).map((columna, i) => (
          <div key={i}>
            {columna.map((f) => (
              <FilaDeFit
                key={f.id}
                nombre={f.nombre}
                efecto={sinMarcas(f.efecto) || '[efecto del fit]'}
                peso={grupo === 'origen' ? undefined : (f.peso ?? '[n]')}
                etiqueta={
                  f.stat ?? deQuien(f) ?? (grupo === 'natural' ? f.requisito : null)
                }
                a={`?${new URLSearchParams({ q: f.nombre })}`}
                marcado={f.nombre === buscado}
              />
            ))}
          </div>
        ))}
      </div>
    </Columna>
  )
}
export default function FitsDeWiki() {
  const { data: fits, error, mutate } = useFitsDeWiki()
  const { data: portadas = [] } = usePaginas('portada')
  const [elegido, elige] = useNota('grupo')
  const grupo = elegido in GRUPOS ? (elegido as Grupo) : 'todos'
  return (
    <>
      <Cabecera alto={488}>
        <TituloDePagina titulo="Fits" recuento={fits && `${fits.length} entradas`} />
        <p className="t-lore" style={{ maxWidth: 600 }}>
          {portadas.find((p) => p.slug === 'portada-fits')?.contenido}
        </p>
        <Filtros
          nombre="Clase de fit"
          opciones={FILTROS}
          elegido={grupo}
          elige={(cual) => elige(cual === 'todos' ? '' : cual)}
        />
        <div className="rombo-de-coste">
          <Peso lado={352} n={<span className="t-numero-pieza">100</span>} />
          <span className="t-dato">puntos de nivel en una estadística</span>
        </div>
      </Cabecera>
      <Columna g={72} className="margen" style={{ paddingTop: 80 }}>
        {error && <NoCarga que="los fits" reintenta={() => mutate()} />}
        {!fits && !error && <Cargando filas={8} />}
        {fits && grupo === 'todos' && (
          <>
            <Lista grupo="estadistica" fits={fits} enDosColumnas />
            <div className="dos-de-fits listas">
              <Lista grupo="origen" fits={fits} enDosColumnas={false} />
              <Lista grupo="natural" fits={fits} enDosColumnas={false} />
            </div>
          </>
        )}
        {fits && grupo !== 'todos' && <Lista grupo={grupo} fits={fits} enDosColumnas />}
      </Columna>
    </>
  )
}
