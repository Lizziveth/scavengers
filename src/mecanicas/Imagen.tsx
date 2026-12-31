import type { CSSProperties } from 'react'
import '../hoja/Retrato.css'
import { Rombo } from '../piezas/Rombo.tsx'
import { SubeImagen } from '../piezas/SubeImagen.tsx'
type Props = {
  imagen: string | null
  estilo: CSSProperties
  /** Con esto, pulsar la imagen la cambia */
  sube?: (imagen: string) => void
  arco?: boolean
  rombo?: boolean
}
/** La imagen de una entrada de la wiki, o su hueco */
export function Imagen({ imagen, estilo, sube, arco = true, rombo = arco }: Props) {
  if (sube) return <SubeImagen {...{ imagen, estilo, arco, rombo }} alSubir={sube} />

  const forma = arco ? '' : 'rectangulo'
  if (imagen) {
    return (
      <div className={`retrato f-nicho ${forma}`} style={estilo}>
        <img src={imagen} alt="" loading="lazy" />
      </div>
    )
  }
  return (
    <div className={`retrato vacio ${forma}`} style={estilo}>
      {rombo && Number(estilo.width) > 176 && (
        <Rombo lado={34} color="none" borde="var(--laton)" />
      )}
      Sin imagen
    </div>
  )
}
