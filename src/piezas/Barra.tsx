import { numero, porcentaje } from '../lib/numeros.ts'
import { Fila } from './Caja.tsx'
import './Barra.css'
type PropsPista = {
  tipo: 'vida' | 'sp' | 'xp' | 'cuantos'
  ahora: number
  max: number
  nombre: string
  alta?: boolean
}
export function Pista({ tipo, ahora, max, nombre, alta }: PropsPista) {
  return (
    <div
      className={alta ? 'pista alta' : 'pista'}
      role="meter"
      aria-label={nombre}
      aria-valuenow={ahora}
      aria-valuemin={0}
      aria-valuemax={max}
      aria-valuetext={`${numero(ahora)} de ${numero(max)}`}
    >
      <i className={tipo} style={{ width: `${porcentaje(ahora, max)}%` }} />
    </div>
  )
}
type Props = Omit<PropsPista, 'alta'> & {
  tamano: 'grande' | 'fina' | 'mini'
  /** Número de 48 en vez de 40 */
  destaca?: boolean
}
export function Barra({ tamano, destaca, ...p }: Props) {
  const [a, m] = [numero(p.ahora), numero(p.max)]
  return (
    <div style={{ display: 'grid', gap: tamano === 'mini' ? 4 : 8, minWidth: 0 }}>
      {tamano === 'grande' && (
        <Fila g={8} alinea="baseline">
          <span className="t-boton" style={{ width: 48 }}>
            {p.nombre}
          </span>
          <span className={destaca ? 't-numero-grande' : 't-numero'}>{a}</span>
          <span className="suave">de {m}</span>
        </Fila>
      )}
      {tamano === 'fina' && (
        <Fila reparte="space-between" className="t-dato">
          <b className="t-dato-fuerte">{p.nombre}</b>
          <span className="suave">
            <b style={{ color: 'var(--texto)' }}>{a}</b> de {m}
          </span>
        </Fila>
      )}
      {tamano === 'mini' && (
        <Fila reparte="space-between" className="t-dato">
          <span className="suave">{p.nombre}</span>
          <span>{`${a} / ${m}`}</span>
        </Fila>
      )}
      <Pista {...p} alta={tamano === 'grande'} />
    </div>
  )
}
