import { CAMBIOS, type TipoDeCambio } from '../lib/cronica/tipos.ts'
import { Texto } from '../piezas/Texto.tsx'
import './Cronica.css'
/** El signo con su color. El menos se dibuja con el largo, − */
export function Signo({ tipo }: { tipo: TipoDeCambio }) {
  const [nombre, color] = CAMBIOS[tipo]
  return (
    <span
      className="signo-de-cambio t-simbolo"
      style={{ color: `var(--${color})` }}
      role="img"
      aria-label={nombre}
    >
      {tipo === '-' ? '−' : tipo}
    </span>
  )
}
export function BloqueDeCambio({ tipo, texto }: { tipo: TipoDeCambio; texto: string }) {
  return (
    <div className={`bloque-de-cambio c-${CAMBIOS[tipo][1]}`}>
      <Signo tipo={tipo} />
      <p>
        <Texto>{texto}</Texto>
      </p>
    </div>
  )
}
