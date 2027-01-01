import type { ReactNode } from 'react'
import { Link, type To } from 'react-router'
import type { DatoSuelto } from '../lib/hoja/habilidades.ts'
import { TIPOS, type TipoDeHabilidad } from '../lib/tipos.ts'
import { Columna, Fila } from './Caja.tsx'
import { Dato } from './Dato.tsx'
import { Accion } from './Enlace.tsx'
import { Badge, Chip } from './Etiqueta.tsx'
import { Modificada } from './Modificada.tsx'
import { Gema, Rombo } from './Rombo.tsx'
import './Habilidad.css'
type UnTipo = [clave: string, texto: string, gema: TipoDeHabilidad]
const ORDEN = (['dano', 'buff', 'debuff', 'utilidad', 'cura', 'pasiva'] as const).map(
  (tipo): UnTipo => [tipo, TIPOS[tipo], tipo],
)

type PropsFiltros = {
  /** Cuántas hay de cada tipo */
  cuentas: Record<string, number>
  elegido: string
  elige: (tipo: string) => void
  apagados?: boolean
  /** Si no son los de habilidad: los de estados */
  tipos?: UnTipo[]
}
export function FiltrosDeTipo(p: PropsFiltros) {
  const { cuentas, elegido, elige, apagados, tipos = ORDEN } = p
  return (
    <div
      className={tipos === ORDEN ? 'filtros-de-tipo' : 'filtros-de-tipo cinco'}
      role="group"
      aria-label="Tipo"
    >
      {tipos.map(([tipo, texto, gema]) => (
        <button
          key={tipo}
          type="button"
          className="filtro-de-tipo"
          aria-pressed={elegido === tipo}
          disabled={apagados}
          onClick={() => elige(elegido === tipo ? '' : tipo)}
        >
          <Gema tipo={gema} ancho={32} alto={36} />
          <span>
            <b className="t-numero-fila">{cuentas[tipo] ?? 0}</b>
            <span className="t-dato">{texto}</span>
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
  pendiente?: boolean
  propia?: boolean
  /** No es igual que en la wiki */
  cambiada?: boolean
  datos?: DatoSuelto[]
  /** A la derecha del todo: de qué clase es, en el índice de Mecánicas */
  derecha?: ReactNode
  abre?: () => void
}
/** Crítico, 20+ si dice con qué tirada. Si no, Solo con crítico */
export function Critico({ datos = [] }: { datos?: DatoSuelto[] }) {
  const cuando = datos.find(([nombre]) => nombre === 'Crítico')?.[1]
  if (!cuando) return null
  return <Badge tono="laton">{/\d/.test(cuando) ? `Crítico, ${cuando}` : cuando}</Badge>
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
      <span className="nombre">
        {p.nombre} {p.cambiada && <Modificada />}
      </span>
      <span className="efecto">{p.efecto || '[qué hace]'}</span>
      {p.formula && <Badge>{p.formula}</Badge>}
      {p.pendiente && <Badge>Sin fórmula</Badge>}
      <Critico datos={p.datos} />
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
        {p.cambiada && <Badge tono="laton">Modificada en esta hoja</Badge>}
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
