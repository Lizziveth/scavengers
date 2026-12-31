import { direccion } from '../lib/retrato.ts'
import { Rombo } from '../piezas/Rombo.tsx'
import './Retrato.css'
type Props = {
  imagen: string | null
  nombre: string
  ancho: number
  alto: number
  /** Lo que se lee cuando no hay imagen */
  vacio?: string
}
export function Retrato({ imagen, nombre, ancho, alto, vacio = 'Sin retrato' }: Props) {
  const medida = { width: ancho, height: alto }
  if (!imagen) {
    return (
      <div className="retrato vacio" style={medida}>
        {ancho > 100 && <Rombo lado={34} color="none" borde="var(--laton)" />}
        {ancho > 60 && vacio}
      </div>
    )
  }
  return (
    <div className="retrato f-nicho" style={medida}>
      <img
        src={direccion(imagen, `${ancho}x${alto}`)}
        alt={nombre}
        width={ancho}
        height={alto}
        loading={ancho === 296 ? 'lazy' : undefined}
        onError={(e) => {
          const otra = direccion(imagen, '296x376')
          if (!e.currentTarget.src.endsWith(otra)) e.currentTarget.src = otra
        }}
      />
    </div>
  )
}
