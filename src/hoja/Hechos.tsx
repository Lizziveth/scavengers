import type { TextoDeHoja } from '../lib/hoja/textos.ts'
import { Pulsable } from '../piezas/Pulsable.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './Hechos.css'
type Props = { lista: TextoDeHoja[]; edita?: (t: TextoDeHoja) => void }
/** Lo que ha pasado, de lo último a lo primero. El último lleva el remache rosa */
export function Hechos({ lista, edita }: Props) {
  if (!lista.length) return <p className="suave">[hechos]</p>
  return (
    <ol className="hechos">
      {lista.map((h, i) => (
        <li key={h.id}>
          <Rombo color={i ? 'var(--laton)' : 'var(--runa)'} />
          <Pulsable nombre={`Editar ${h.titulo}`} edita={edita && (() => edita(h))}>
            <span className="t-dato suave">{h.contenido || 'Sesión [n.º]'}</span>
            <span>{h.titulo}</span>
          </Pulsable>
        </li>
      ))}
    </ol>
  )
}
