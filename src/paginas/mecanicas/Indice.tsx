import type { ReactNode } from 'react'
import { Link } from 'react-router'
import { ELEMENTOS } from '../../lib/elementos.ts'
import { usePaginas, useRecuentos, useVarias } from '../../lib/mecanicas/pedir.ts'
import {
  CATEGORIAS,
  type Categoria,
  type Nivel,
  type Pagina,
} from '../../lib/mecanicas/tipos.ts'
import type { TipoDeHabilidad } from '../../lib/tipos.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Elemento } from '../../piezas/Elemento.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Peso } from '../../piezas/FilaDeFit.tsx'
import { Gema } from '../../piezas/Rombo.tsx'
import './Indice.css'
/** Adónde lleva cada casilla, qué cuenta de recuentos enseña y con qué palabra */
const CASILLAS: Record<string, [ruta: string, cuenta: string, palabra?: string]> = {
  'portada-reglas': ['reglas', 'regla'],
  'portada-clases': ['clases', 'clases', 'entradas'],
  'portada-razas': ['razas', 'razas', 'entradas'],
  'portada-estados': ['estados', 'estado', 'entradas'],
  'portada-habilidades': ['habilidades', 'habilidades'],
  'portada-fits': ['fits', 'fits'],
  'portada-objetos': ['objetos', 'objetos'],
  'portada-glosario': ['glosario', 'termino'],
  'portada-elementos': ['elementos', 'elemento'],
}
function Estadistica() {
  const { data = [] } = usePaginas('regla')
  const partes: Nivel[] = data.find((r) => r.slug === 'estadisticas')?.niveles ?? []
  const total = partes.at(-1)
  return (
    <div className="nicho-de-casilla f-nicho">
      <Columna g={8} style={{ width: '100%', padding: '0 24px' }}>
        {partes.slice(0, -1).map((p) => (
          <Dato key={p.nombre} nombre={p.nombre ?? ''}>
            <b className="t-boton">{p.valor}</b>
          </Dato>
        ))}
        <span className="total">
          <span className="t-subtitulo laton">{total?.nombre}</span>
          <span className="t-numero">{total?.valor}</span>
        </span>
      </Columna>
    </div>
  )
}
function Habilidades({ nombres }: { nombres: string[] }) {
  const { data = [] } = useVarias('habilidad', nombres)
  const enOrden = nombres.flatMap((n) => data.find((h) => h.nombre === n) ?? [])
  return (
    <ul className="muestra-de-habilidades">
      {enOrden.map((h) => (
        <li key={h.nombre}>
          <Gema tipo={h.color as TipoDeHabilidad} ancho={16} alto={18} />
          <b className="t-boton">{h.nombre}</b>
          <span className="t-dato suave">{h.datos.formula ?? '—'}</span>
        </li>
      ))}
    </ul>
  )
}
const gemas = (cuales: Categoria[]) => (
  <div className="gemas">
    {cuales.map((c) => (
      <span key={c}>
        <Gema tipo={CATEGORIAS[c][1]} ancho={56} alto={58} />
        {CATEGORIAS[c][0]}
      </span>
    ))}
  </div>
)
function muestra(p: Pagina): ReactNode {
  const cosas = p.niveles as unknown as string[]
  const [primera] = cosas
  switch (p.slug) {
    case 'portada-reglas':
      return <Estadistica />
    case 'portada-razas':
      return (
        <div className="nicho-de-casilla arco f-nicho">
          <img src={primera} alt="" loading="lazy" />
        </div>
      )
    case 'portada-clases':
      return (
        <>
          <div className="nicho-de-casilla arco f-nicho" />
          <img className="arma" src={primera} alt="" />
        </>
      )
    case 'portada-estados':
      return (
        <div className="nicho-de-casilla f-nicho">
          {gemas(['buff', 'debuff', 'control'])}
          {gemas(['turno', 'terreno'])}
        </div>
      )
    case 'portada-habilidades':
      return <Habilidades nombres={cosas} />
    case 'portada-fits':
      return (
        <div className="nicho-de-casilla f-nicho">
          <Peso lado={158} n={<span className="t-numero-pieza">{primera}</span>} />
        </div>
      )
    case 'portada-objetos':
      return (
        <div className="nicho-de-casilla f-nicho">
          <img src={primera} alt="" loading="lazy" />
        </div>
      )
    case 'portada-elementos':
      return (
        <div className="todos-los-elementos">
          {ELEMENTOS.map((e) => (
            <Elemento key={e} clave={e} lado={64} />
          ))}
        </div>
      )
    default:
      return (
        <ul className="muestra-de-letras">
          {cosas.map((termino) => (
            <li key={termino}>
              <span className="t-numero laton">{termino[0]}</span>
              {termino}
            </li>
          ))}
        </ul>
      )
  }
}
export default function Indice() {
  const { data = [], error, isLoading, mutate } = usePaginas('portada')
  const casillas = data.filter((p) => p.slug in CASILLAS)
  const { data: cuentas = [] } = useRecuentos()
  const cuantas = (que: string) => cuentas.find((c) => c.que === que)?.count ?? 0
  return (
    <Columna g={40} className="margen" style={{ paddingTop: 56 }}>
      <TituloDePagina titulo="Mecánicas" />
      {error && <NoCarga que="las secciones" reintenta={() => mutate()} />}
      {isLoading && <Cargando filas={8} />}
      {casillas.length > 0 && (
        <nav className="placa indice f-superficie" aria-label="Secciones de Mecánicas">
          {casillas.map((p) => {
            const [ruta, cuenta, palabra] = CASILLAS[p.slug] ?? ['', '']
            return (
              <Link
                key={p.id}
                to={`/mecanicas/${ruta}`}
                className={`casilla c-${ruta}`}
              >
                <div className="ilustracion" aria-hidden="true">
                  {muestra(p)}
                </div>
                <div className="pie-de-casilla">
                  <div className="dato">
                    <b className="t-subtitulo">{p.nombre}</b>
                    <i />
                    <span className="t-dato">
                      {cuantas(cuenta)} {palabra}
                    </span>
                  </div>
                  <span className="t-dato suave">{p.resumen}</span>
                </div>
              </Link>
            )
          })}
        </nav>
      )}
    </Columna>
  )
}
