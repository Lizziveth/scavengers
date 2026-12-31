import { Link } from 'react-router'
import { haceCuanto } from '../lib/fecha.ts'
import type { EnPanel } from '../lib/panel.ts'
import { useWiki } from '../lib/wiki.ts'
import { Accion } from '../piezas/Enlace.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './FilaDeMecanica.css'
type Props = {
  pagina: EnPanel
  /** En una evolución oculta: de quién sale y a qué nivel */
  secreta?: string
  edita: (cual: string) => void
}
export function FilaDePagina({ pagina: p, secreta, edita }: Props) {
  const { guarda } = useWiki(p.tabla)
  const alCambiar = (seVe: boolean) =>
    guarda(
      p.id,
      { oculta: !seVe },
      p.nombre,
      seVe ? `Ya se ve: ${p.nombre}` : `Oculta: ${p.nombre}`,
    )
  return (
    <div className={secreta ? 'fila-mecanica secreta' : 'fila-mecanica'}>
      <Link to={p.ruta} className="nombre t-boton">
        {secreta && <Rombo color="var(--debuff)" />}
        {p.nombre}
      </Link>
      <span className="de suave">{secreta ?? p.categoria}</span>
      <span className="cambio suave">Cambiada {haceCuanto(p.cambiada)}</span>
      {p.categoria === 'Portadas' ? (
        <i className="sin-interruptor" />
      ) : (
        <Interruptor
          nombre={`Los jugadores ven ${p.nombre}`}
          encendido={!p.oculta}
          cambia={alCambiar}
        />
      )}
      <Accion
        aria-label={`Editar ${p.nombre}`}
        onClick={() => edita(`${p.tabla}-${p.id}`)}
      >
        Editar
      </Accion>
    </div>
  )
}
