import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
const APARTADOS = [
  ['Fits de estadística', 'Se obtienen con 100 puntos de nivel o un 20 natural'],
  ['Fits de clase y raza', ' '],
  ['Fits naturales', ''],
]
type Props = { anadeNatural?: () => void }
export function FitsVacios({ anadeNatural }: Props) {
  return (
    <Columna g={32}>
      {APARTADOS.map(([titulo, nota]) => (
        <Fila key={titulo} reparte="space-between" className="apartado-vacio">
          <h2 className="t-titulo-medio">{titulo}</h2>
          {nota.trim() && <span className="t-dato suave">{nota}</span>}
          {!nota && anadeNatural && <Accion onClick={anadeNatural}>+ Añadir</Accion>}
        </Fila>
      ))}
    </Columna>
  )
}
