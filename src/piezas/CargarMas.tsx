import { Boton } from './Boton.tsx'
import { Fila } from './Caja.tsx'
type Props = {
  vistas: number
  total: number
  /** estados, habilidades… */
  que: string
  mas: () => void
}
/** Al final de una lista larga: cuántas se ven y un botón para seguir */
export function CargarMas({ vistas, total, que, mas }: Props) {
  if (!total) return null
  return (
    <Fila g={16} reparte="space-between" className="cargar-mas">
      <span className="t-dato suave" role="status">
        {vistas} de {total} {que}
      </span>
      {vistas < total && <Boton onClick={mas}>Cargar más</Boton>}
    </Fila>
  )
}
