import { Link } from 'react-router'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { Fila } from '../../piezas/Caja.tsx'
import { Contador } from '../../piezas/Contador.tsx'
import { Rombo } from '../../piezas/Rombo.tsx'
const MODOS = [
  ['ataque', 'Ataque', '?'],
  ['defensa', 'Defensa', '?modo=defensa'],
] as const
type Props = { c: Calculadora; modo: 'ataque' | 'defensa' }
export function Modo({ c, modo }: Props) {
  const { ronda, mods, combate } = c
  const turno = ronda % 2 ? 'impar' : 'par'
  // Tic en las impares y Tac en las pares, si la hoja tiene algo así
  const suya = combate.activos.find(
    (a) =>
      a.efecto.cuando === turno &&
      mods.some((m) => m.id === a.id && m.control === 'automatica'),
  )
  const nombre = suya?.efecto.nombre
  return (
    <div className="modo-y-ronda">
      <nav className="modos" aria-label="Qué calculas">
        {MODOS.map(([cual, texto, a]) => (
          <Link
            key={cual}
            to={a}
            replace
            preventScrollReset
            className="t-boton"
            aria-current={cual === modo ? 'true' : undefined}
          >
            <Rombo color="var(--runa)" />
            {texto}
          </Link>
        ))}
      </nav>
      <Fila g={16}>
        <span className="suave">
          {nombre ? `${nombre}, ronda ${turno}` : `Ronda ${turno}`}
        </span>
        <b className="t-boton">Ronda</b>
        <Contador nombre="Ronda" valor={ronda} min={1} cambia={c.pasaRonda} />
      </Fila>
    </div>
  )
}
