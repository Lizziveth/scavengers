import type { Companero, Hoja } from '../lib/hoja/tipos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { TarjetaDeNPC } from '../piezas/TarjetaDeNPC.tsx'
import { Retrato } from './Retrato.tsx'
import './Companeros.css'
/** Sin compañero, añade uno */
type Props = { hoja: Hoja; edita?: (c?: Companero) => void }
function Grande({ c, edita }: { c: Companero; edita?: () => void }) {
  const dentro = (
    <>
      <Retrato
        imagen={c.datos.imagen ?? null}
        nombre=""
        ancho={296}
        alto={376}
        vacio={edita ? 'Subir imagen' : undefined}
      />
      <span className="datos">
        <Fila reparte="space-between" alinea="baseline" g={8}>
          <b className="t-subtitulo">{c.titulo}</b>
          <span className="t-dato">Nivel {c.datos.nivel}</span>
        </Fila>
        <span className="suave">{c.contenido}</span>
      </span>
    </>
  )
  if (!edita) return <div className="companero">{dentro}</div>
  return (
    <button type="button" className="companero" onClick={edita}>
      {dentro}
    </button>
  )
}
export function Companeros({ hoja, edita }: Props) {
  const { companeros } = hoja
  const grandes = companeros.filter((c) => c.datos.nivel !== undefined)
  const pequenos = companeros.filter((c) => c.datos.nivel === undefined)
  const hay = companeros.length > 0
  if (!hay && !edita) return null
  return (
    <Columna g={24} className={hay ? '' : 'apartado-vacio'}>
      <Fila reparte="space-between">
        <h2 className={hay ? 't-titulo-medio' : 't-subtitulo'}>Compañeros</h2>
        {edita && (
          <Accion aria-label="Añadir compañero" onClick={() => edita()}>
            + Añadir
          </Accion>
        )}
      </Fila>
      {grandes.length > 0 && (
        <div className="companeros grandes">
          {grandes.map((c) => (
            <Grande key={c.id} c={c} edita={edita && (() => edita(c))} />
          ))}
        </div>
      )}
      {pequenos.length > 0 && (
        <div className="companeros">
          {pequenos.map((c) => (
            <TarjetaDeNPC
              key={c.id}
              nombre={c.titulo}
              etiqueta={c.datos.etiqueta}
              texto={c.contenido}
              imagen={c.datos.imagen}
              edita={edita && (() => edita(c))}
            />
          ))}
        </div>
      )}
    </Columna>
  )
}
