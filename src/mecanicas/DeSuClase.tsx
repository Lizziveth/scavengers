import { useState } from 'react'
import { Link } from 'react-router'
import type { DatoSuelto } from '../lib/hoja/habilidades.ts'
import { useCreadaEn } from '../lib/hoja/lista.ts'
import { esFusion, NATURALES, nombreDeElemento, OTROS } from '../lib/elementos.ts'
import { useDePocoEnPoco, useNota } from '../lib/notas.ts'
import { separaPorElemento, type DeUnElemento } from '../lib/mecanicas/porElemento.ts'
import { useFitsDeWiki, useHabilidadesDeWiki } from '../lib/mecanicas/pedir.ts'
import type {
  FitDeWiki,
  HabilidadDeWiki,
  OrigenEntero,
} from '../lib/mecanicas/tipos.ts'
import { enLaWiki, rutaDeOrigen } from '../lib/mecanicas/ruta.ts'
import { sinMarcas } from '../lib/texto.ts'
import { usoDe, useUsos } from '../lib/mecanicas/usos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CargarMas } from '../piezas/CargarMas.tsx'
import { Elemento } from '../piezas/Elemento.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { FilaDeFit } from '../piezas/FilaDeFit.tsx'
import { Filtro } from '../piezas/Filtro.tsx'
import { Grupo } from '../piezas/Grupo.tsx'
import { FilaDeHabilidad, HabilidadAbierta } from '../piezas/Habilidad.tsx'
import './DeSuClase.css'
type PropsFila = { habilidad: HabilidadDeWiki; origen?: OrigenEntero }
/** Una habilidad de la wiki. Al pulsarla se abre ahí mismo */
export function HabilidadDeLista({ habilidad: h, origen }: PropsFila) {
  const [abierta, setAbierta] = useState(false)
  const autor = useCreadaEn(h.creada_en)
  const sueltos: DatoSuelto[] = [...h.datos]
  if (h.coste && !h.datos.some(([nombre]) => nombre === 'Gasta')) {
    sueltos.push(['Gasta', h.coste])
  }
  if (autor) sueltos.push(['De la hoja de', autor])
  const datos = {
    ...h,
    efecto: sinMarcas(h.efecto),
    pendiente: h.formula_estado === 'pendiente',
    datos: sueltos,
    /* En la wiki, `cambiada` es la fecha del último cambio */
    cambiada: false,
  }
  const enlace = origen && (
    <Link className="de-quien" to={rutaDeOrigen(origen)}>
      {origen.nombre}
    </Link>
  )
  if (abierta) {
    return (
      <div className="con-origen">
        <HabilidadAbierta {...datos} cierra={() => setAbierta(false)} />
      </div>
    )
  }
  return (
    <div className={origen ? 'con-origen' : undefined}>
      <FilaDeHabilidad
        {...datos}
        formula={h.formula ?? (datos.pendiente ? null : '—')}
        abre={() => setAbierta(true)}
      />
      {enlace}
    </div>
  )
}
const FitsDeLista = ({ fits }: { fits: FitDeWiki[] }) =>
  fits.map((f) => (
    <FilaDeFit
      key={f.id}
      nombre={f.nombre}
      efecto={sinMarcas(f.efecto) || '[efecto del fit]'}
      a={`/mecanicas/fits?${new URLSearchParams({ q: f.nombre })}`}
    />
  ))
type Props = {
  id: number
  nombre: string
  /** Los fits a la izquierda y las habilidades a la derecha */
  enDos?: boolean
}
/** Fits, habilidades y características de una clase o una raza */
export function DeSuClase({ id, nombre, enDos }: Props) {
  const { data: todosLosFits } = useFitsDeWiki()
  const { data: todas } = useHabilidadesDeWiki()
  const suyos = todosLosFits?.filter((f) => f.origen_id === id) ?? []
  const suyas = todas?.filter((h) => h.origen_id === id) ?? []
  // En una clase con elementos, arriba van los de todos y abajo, los de cada uno
  const porElemento = separaPorElemento(suyos, suyas)
  const { fits, habilidades: lista, aMano } = porElemento.base
  const { vistas, mas } = useDePocoEnPoco(lista, 20)
  const conElementos = porElemento.grupos.length > 0
  const base = (
    <Columna g={24}>
      <h2 className="t-titulo-medio">
        {conElementos
          ? `Lo que tiene todo ${nombre}`
          : 'Fits, habilidades y características'}
      </h2>
      <div className={enDos ? 'de-su-clase en-dos' : 'de-su-clase'}>
        <div>
          <FitsDeLista fits={fits} />
          {todosLosFits && !fits.length && (
            <FilaDeFit
              nombre={`[Fit de ${nombre}]`}
              efecto="[efecto del fit]"
              a="/mecanicas/fits"
            />
          )}
        </div>
        <div>
          {vistas.map((h) => (
            <HabilidadDeLista key={h.id} habilidad={h} />
          ))}
          {lista.length > 20 && (
            <CargarMas
              vistas={vistas.length}
              total={lista.length}
              que="habilidades"
              mas={mas}
            />
          )}
          {todas && !lista.length && (
            <div className="fila-habilidad por-escribir">
              <span className="tipo t-dato suave">[tipo]</span>
              <span className="nombre">[Habilidad de {nombre}]</span>
              <span className="efecto">[efecto de la habilidad]</span>
              <Badge>[fórmula]</Badge>
            </div>
          )}
        </div>
      </div>
      {aMano.length > 0 && (
        <Grupo titulo="Fits que da el GM" recuento={`${aMano.length} fits`} fino>
          <div className="fits-del-gm">
            <FitsDeLista fits={aMano} />
          </div>
        </Grupo>
      )}
    </Columna>
  )
  if (!conElementos) return base
  return (
    <Columna g={72}>
      {base}
      <PorElemento grupos={porElemento.grupos} enDos={enDos} />
    </Columna>
  )
}
type PropsPorElemento = { grupos: DeUnElemento[]; enDos?: boolean }
/** Lo que llega con cada elemento. Se puede ver uno solo */
function PorElemento({ grupos, enDos }: PropsPorElemento) {
  const [ver, elige] = useNota('elemento')
  const { usos } = useUsos()
  const puede = (e: string) => usoDe(usos, e) !== 'no'
  const conAlgo = grupos.map((g) => g.clave).filter(puede)
  const orden = [...NATURALES, ...OTROS, ...conAlgo.filter(esFusion)]
  const claves = orden.filter((e) => conAlgo.includes(e))
  const vistos = claves.filter((e) => !ver || e === ver)
  // Los que puede usar y de los que todavía no hay nada
  const vacios = [...NATURALES, ...OTROS].filter(
    (e) => puede(e) && !conAlgo.includes(e),
  )
  return (
    <section className="por-elemento">
      <Columna g={8}>
        <h2 className="t-titulo-medio">Por elemento</h2>
        <p className="suave">Llegan a la hoja de quien tiene ese elemento.</p>
      </Columna>
      <Fila g={8} role="group" aria-label="Elemento" className="de-que">
        <Filtro activo={!ver} alPulsar={() => elige('')}>
          Todos
        </Filtro>
        {claves.map((e) => (
          <Filtro key={e} activo={ver === e} alPulsar={() => elige(e)}>
            <Elemento clave={e} lado={24} />
            {nombreDeElemento(e)}
          </Filtro>
        ))}
      </Fila>
      {vistos.map((e) => {
        const g = grupos.find((x) => x.clave === e)
        return (
          <section key={e}>
            <Link to={enLaWiki(e)} className="de-este">
              <Elemento clave={e} lado={72} />
              <h3 className="t-subtitulo">{nombreDeElemento(e)}</h3>
            </Link>
            <div className={enDos ? 'de-su-clase en-dos' : 'de-su-clase'}>
              <div>
                <FitsDeLista fits={g?.fits ?? []} />
                {!g?.fits.length && <p className="suave por-llegar">[fit]</p>}
              </div>
              <div>
                {g?.habilidades.map((h) => (
                  <HabilidadDeLista key={h.id} habilidad={h} />
                ))}
                {!g?.habilidades.length && (
                  <p className="suave por-llegar">[habilidades]</p>
                )}
              </div>
            </div>
          </section>
        )
      })}
      {!ver && vacios.length > 0 && (
        <Columna g={16}>
          <h3 className="t-dato-fuerte">
            También puede usar estos, todavía sin fits ni habilidades
          </h3>
          <Fila g={8} style={{ flexWrap: 'wrap', rowGap: 16 }}>
            {vacios.map((e) => (
              <Link key={e} to={enLaWiki(e)} className="sin-nada">
                <Elemento clave={e} lado={40} />
                {nombreDeElemento(e)}
              </Link>
            ))}
          </Fila>
        </Columna>
      )}
    </section>
  )
}
