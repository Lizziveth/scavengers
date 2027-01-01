import { experienciaHasta, NIVEL_MAXIMO, paraSubir } from '../lib/hoja/niveles.ts'
import { numero } from '../lib/numeros.ts'
import { Grupo } from '../piezas/Grupo.tsx'
import './TablaDeExperiencia.css'

const DE_GOLPE = 50
const TRAMOS = Array.from({ length: NIVEL_MAXIMO / DE_GOLPE }, (_, i) => i * DE_GOLPE)

function Tramo({ desde }: { desde: number }) {
  // El último nivel no tiene siguiente
  const cuantos = Math.min(DE_GOLPE, NIVEL_MAXIMO - 1 - desde)
  return (
    <table className="tabla-de-xp">
      <thead className="t-dato suave">
        <tr>
          <th scope="col">Nivel</th>
          <th scope="col">Para el siguiente</th>
          <th scope="col">Total</th>
        </tr>
      </thead>
      <tbody>
        {Array.from({ length: cuantos }, (_, i) => {
          const nivel = desde + i + 1
          return (
            <tr key={nivel}>
              <th scope="row">{nivel}</th>
              <td>{numero(paraSubir(nivel))}</td>
              <td>{numero(experienciaHasta(nivel + 1))}</td>
            </tr>
          )
        })}
      </tbody>
    </table>
  )
}

/** Lo que cuesta cada nivel. Sale de la misma cuenta que usan las hojas */
export function TablaDeExperiencia() {
  return (
    <div>
      {TRAMOS.map((desde) => (
        <Grupo
          key={desde}
          fino
          abierto={!desde}
          titulo={`Niveles ${desde + 1} a ${desde + DE_GOLPE}`}
          recuento={`${numero(experienciaHasta(desde + DE_GOLPE))} para el ${desde + DE_GOLPE}`}
        >
          <Tramo desde={desde} />
        </Grupo>
      ))}
    </div>
  )
}
