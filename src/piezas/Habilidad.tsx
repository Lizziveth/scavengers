import type { ReactNode } from 'react'
import { Link, type To } from 'react-router'
import type { DatoSuelto } from '../lib/hoja/habilidades.ts'
import { TIPOS, type TipoDeHabilidad } from '../lib/tipos.ts'
import { Columna, Fila } from './Caja.tsx'
import { Dato } from './Dato.tsx'
import { Accion } from './Enlace.tsx'
import { Badge, Chip } from './Etiqueta.tsx'
import { Gema, Rombo } from './Rombo.tsx'
import './Habilidad.css'
const ORDEN: TipoDeHabilidad[] = [
  'dano',
  'buff',
  'debuff',
  'utilidad',
  'cura',
  'pasiva',
]
type PropsFiltros = {
  /** Cuántas hay de cada tipo */
  cuentas: Record<string, number>
  elegido: string
  elige: (tipo: string) => void
  apagados?: boolean
}
export function FiltrosDeTipo({ cuentas, elegido, elige, apagados }: PropsFiltros) {
  return (
    <div className="filtros-de-tipo" role="group" aria-label="Tipo de habilidad">
      {ORDEN.map((tipo) => (
        <button
          key={tipo}
          type="button"
          className="filtro-de-tipo"
          aria-pressed={elegido === tipo}
          disabled={apagados}
          onClick={() => elige(elegido === tipo ? '' : tipo)}
        >
          <Gema tipo={tipo} ancho={32} alto={36} />
          <span>
            <b className="t-numero-fila">{cuentas[tipo] ?? 0}</b>
            <span className="t-dato">{TIPOS[tipo]}</span>
          </span>
        </button>
      ))}
    </div>
  )
}
type PropsEnlace = { a: To; texto: string; cuantas?: number; activo?: boolean }
export function EnlaceLateral({ a, texto, cuantas, activo }: PropsEnlace) {
  return (
    <Link
      to={a}
      className="enlace-lateral"
      aria-current={activo ? 'true' : undefined}
      preventScrollReset
    >
      <Rombo color="var(--runa)" />
      <span>{texto}</span>
      {cuantas !== undefined && <b>{cuantas}</b>}
    </Link>
  )
}
type PropsFila = {
  nombre: string
  tipo: TipoDeHabilidad
  efecto: string
  formula?: string | null
  critico?: boolean
  pendiente?: boolean
  propia?: boolean
  datos?: DatoSuelto[]
  /** A la derecha del todo: de qué clase es, en el índice de Mecánicas */
  derecha?: ReactNode
  abre?: () => void
}
/** Crítico, o Crítico, 20+ si dice con qué tirada */
export function Critico({ datos = [] }: { datos?: DatoSuelto[] }) {
  const tirada = datos.find(([nombre]) => nombre === 'Crítico')?.[1]
  return <Badge tono="laton">Crítico{tirada && `, ${tirada}`}</Badge>
}
export function FilaDeHabilidad(p: PropsFila) {
  return (
    <button
      type="button"
      className={p.propia ? 'fila-habilidad propia' : 'fila-habilidad'}
      aria-expanded="false"
      onClick={p.abre}
    >
      <span className="tipo">
        <Chip tipo={p.tipo} />
      </span>
      <span className="nombre">{p.nombre}</span>
      <span className="efecto">{p.efecto || '[qué hace]'}</span>
      {p.formula && <Badge>{p.formula}</Badge>}
      {p.pendiente && <Badge>Sin fórmula</Badge>}
      {p.critico && <Critico datos={p.datos} />}
      {p.derecha}
    </button>
  )
}
type PropsAbierta = PropsFila & {
  datos: DatoSuelto[]
  cierra: () => void
  edita?: () => void
}
export function HabilidadAbierta(p: PropsAbierta) {
  const datos: DatoSuelto[] = [
    ...(p.formula ? [['Fórmula', p.formula] as DatoSuelto] : []),
    ...(p.pendiente ? [['Fórmula', 'Sin fórmula'] as DatoSuelto] : []),
    ...(p.critico && !p.datos.some(([nombre]) => nombre === 'Crítico')
      ? [['Crítico', 'Sí'] as DatoSuelto]
      : []),
    ...p.datos,
  ]
  return (
    <section className="habilidad-abierta" aria-label={p.nombre}>
      <Fila g={16}>
        <span style={{ display: 'flex', width: 104 }}>
          <Chip tipo={p.tipo} />
        </span>
        <h3 className="t-subtitulo" style={{ flex: 1 }}>
          {p.nombre}
        </h3>
        {p.edita && <Accion onClick={p.edita}>Editar</Accion>}
        <Accion onClick={p.cierra} autoFocus>
          Cerrar
        </Accion>
      </Fila>
      <div className="detalle">
        <p>{p.efecto || '[qué hace]'}</p>
        {datos.length > 0 && (
          <Columna g={8}>
            {datos.map(([nombre, valor]) => (
              <Dato key={nombre} nombre={nombre}>
                {valor}
              </Dato>
            ))}
          </Columna>
        )}
      </div>
    </section>
  )
}
