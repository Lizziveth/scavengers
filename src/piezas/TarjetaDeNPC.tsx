import { Retrato } from '../hoja/Retrato.tsx'
import { Columna, Fila } from './Caja.tsx'
import { Badge } from './Etiqueta.tsx'
import './TarjetaDeNPC.css'
type Props = {
  nombre: string
  etiqueta?: string
  texto: string
  imagen?: string | null
  /** Con esto salen los tres puntos */
  edita?: () => void
}
export function TarjetaDeNPC({ nombre, etiqueta, texto, imagen, edita }: Props) {
  return (
    <article className="tarjeta-npc f-superficie">
      <Retrato
        imagen={imagen ?? null}
        nombre=""
        ancho={96}
        alto={120}
        vacio="Subir imagen"
      />
      <Columna g={8} llena alinea="flex-start">
        <Fila g={8} reparte="space-between" style={{ alignSelf: 'stretch' }}>
          <h3 className="t-subtitulo">{nombre}</h3>
          {edita && (
            <button
              type="button"
              className="tres-puntos"
              aria-label={`Editar ${nombre}`}
              onClick={edita}
            >
              <i />
              <i />
              <i />
            </button>
          )}
        </Fila>
        {etiqueta && <Badge>{etiqueta}</Badge>}
        <p className="suave">{texto}</p>
      </Columna>
    </article>
  )
}
