import { Link } from 'react-router'
import { fechaCorta } from '../lib/fecha.ts'
import type { Sesion } from '../lib/historia/tipos.ts'
import './FilaDeSesion.css'
export function FilaDeSesion({ sesion: s }: { sesion: Sesion }) {
  return (
    <Link to={`/historia/sesiones/${s.numero}`} className="fila-de-sesion">
      <span className="t-dato suave">
        Sesión {s.numero}
        {s.oculta && ', borrador'}
      </span>
      <b className="t-subtitulo">{s.titulo}</b>
      <span className="t-dato suave">{fechaCorta(s.fecha)}</span>
      <span className="accion">Leer</span>
    </Link>
  )
}
