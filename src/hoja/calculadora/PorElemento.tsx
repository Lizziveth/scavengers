import { Link } from 'react-router'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
type Props = {
  /** 2, 1 o 0,5 */
  por: number
  cambia: (por: number) => void
  textos: [normal: string, doble: string, mitad: string]
}
/** Si el elemento de un ataque le gana al del otro. Se mira en la tabla y se marca */
export function PorElemento({ por, cambia, textos }: Props) {
  const [normal, doble, mitad] = textos
  return (
    <Columna g={8}>
      <Fila g={16} alinea="baseline">
        <span className="t-dato suave">Elemento</span>
        <Link to="/mecanicas/elementos" className="accion t-dato">
          Ver quién gana a quién
        </Link>
      </Fila>
      <Filtros
        nombre="Elemento"
        opciones={{ n1: normal, n2: doble, 'n0.5': mitad }}
        elegido={`n${por}` as 'n1' | 'n2' | 'n0.5'}
        elige={(cual) => cambia(Number(cual.slice(1)))}
      />
    </Columna>
  )
}
