import { Link } from 'react-router'
import { modificado, nombreDe } from '../lib/hoja/equipo.ts'
import type { Objeto } from '../lib/hoja/tipos.ts'
import { aSlug } from '../lib/slug.ts'
import { Fila } from '../piezas/Caja.tsx'
import { Modificada } from '../piezas/Modificada.tsx'
import './Equipo.css'
export function Silueta({ puesto }: { puesto: string }) {
  return (
    <img className="silueta" src={`/siluetas/silueta-${aSlug(puesto)}.svg`} alt="" />
  )
}
export function Ranura({ carta }: { carta: { nombre: string } | null }) {
  const nombre = carta ? `Carta: ${carta.nombre}` : 'Ranura vacía'
  return (
    <span
      className={carta ? 'ranura' : 'ranura vacia'}
      role="img"
      aria-label={nombre}
      title={nombre}
    />
  )
}
type Props = { puesto: string; objeto?: Objeto; alPulsar?: () => void }
export function Puesto({ puesto, objeto, alPulsar }: Props) {
  if (!objeto) {
    const dentro = (
      <>
        <Silueta puesto={puesto} />
        <span className="t-dato suave">{puesto}</span>
        {alPulsar && <span className="accion">+ Añadir</span>}
      </>
    )
    return alPulsar ? (
      <button type="button" className="puesto vacio" onClick={alPulsar}>
        {dentro}
      </button>
    ) : (
      <div className="puesto vacio">{dentro}</div>
    )
  }
  const foto = objeto.imagen ?? objeto.objeto?.imagen
  const dentro = (
    <>
      <span className="nicho f-nicho">
        {foto ? (
          <img className="foto" src={foto} alt="" loading="lazy" />
        ) : (
          <Silueta puesto={puesto} />
        )}
      </span>
      <span>
        <b className="t-boton">
          {nombreDe(objeto)} {modificado(objeto) && <Modificada />}
        </b>
        <span className="t-dato suave">{objeto.objeto?.conjunto ?? puesto}</span>
      </span>
      {objeto.cartas.length > 0 && (
        <Fila g={8}>
          {objeto.cartas.map((carta, i) => (
            <Ranura key={i} carta={carta} />
          ))}
        </Fila>
      )}
    </>
  )
  if (alPulsar) {
    return (
      <button type="button" className="puesto" onClick={alPulsar}>
        {dentro}
      </button>
    )
  }
  return objeto.objeto ? (
    <Link className="puesto" to={`/mecanicas/objetos/${objeto.objeto.slug}`}>
      {dentro}
    </Link>
  ) : (
    <div className="puesto">{dentro}</div>
  )
}
