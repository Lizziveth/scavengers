import { Rombo } from './Rombo.tsx'
const SITIOS = [
  { top: 0, left: 0 },
  { top: 0, right: 0 },
  { bottom: 0, left: 0 },
  { bottom: 0, right: 0 },
]
/** remaches de fig, la caja de fuera necesita position: relative */
export function Esquinas() {
  return SITIOS.map((sitio, i) => (
    <span key={i} className="esquina" style={sitio}>
      <Rombo />
    </span>
  ))
}
