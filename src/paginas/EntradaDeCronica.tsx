import { useParams } from 'react-router'
import { BloqueDeCambio, Signo } from '../cronica/Cambio.tsx'
import { publicadas, useCronica } from '../lib/cronica/pedir.ts'
import { aSecciones, cuantos } from '../lib/cronica/secciones.ts'
import { CAMBIOS, type Entrada, type TipoDeCambio } from '../lib/cronica/tipos.ts'
import { fechaEnTitulo } from '../lib/fecha.ts'
import { useQuien } from '../lib/quien.ts'
import { Escenario } from '../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceRosa, Vuelta } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import NoExiste from './NoExiste.tsx'
import './EntradaDeCronica.css'
function Recuento({ entrada }: { entrada: Entrada }) {
  const n = cuantos(entrada.cambios)
  return (
    <aside className="en-esta-entrada">
      <h2 className="t-subtitulo">En esta entrada</h2>
      <Columna g={12}>
        {(Object.keys(CAMBIOS) as TipoDeCambio[]).map((tipo) => (
          <div key={tipo} className="dato">
            <Signo tipo={tipo} />
            <span className="suave">{CAMBIOS[tipo][0]}</span>
            <i />
            <b className="t-boton">{n[tipo]}</b>
          </div>
        ))}
      </Columna>
    </aside>
  )
}
export default function EntradaDeCronica() {
  const { version } = useParams()
  const { esGM } = useQuien()
  const { data, error, mutate } = useCronica()
  const e = data?.find((x) => x.version === version)
  if (data && !e) return <NoExiste />
  if (!e) {
    return (
      <div className="margen" style={{ paddingTop: 72 }}>
        <Escenario alto={424} />
        {error ? (
          <NoCarga que="la entrada" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={5} />
        )}
      </div>
    )
  }
  const todas = publicadas(data)
  const anterior = todas[todas.findIndex((x) => x.id === e.id) + 1]
  return (
    <>
      <title>{`${e.version}, Crónica, Scavengers`}</title>
      <header className="margen cabecera-de-entrada">
        <div className="fondo-escenario f-escenario" />
        <Vuelta a="/">Crónica</Vuelta>
        <p className="version" aria-hidden="true">
          {e.version}
        </p>
        <Columna g={16} alinea="flex-start" className="titulo-de-entrada">
          <h1 className="t-titulo">{e.titulo}</h1>
          <Fila g={16} style={{ flexWrap: 'wrap', rowGap: 4 }}>
            <p className="suave">
              {fechaEnTitulo(e.fecha)}, en {e.categoria ?? '[categoría]'}
            </p>
            {!e.publicada && <Badge>Borrador</Badge>}
            {esGM && <EnlaceRosa to={`/panel?entrada=${e.id}`}>Editar</EnlaceRosa>}
          </Fila>
        </Columna>
      </header>
      <div className="margen cuerpo-de-entrada">
        <Recuento entrada={e} />
        <Columna g={48} className="cambios">
          {aSecciones(e.cambios).map((s, i) => (
            <section key={i}>
              {s.nombre && <h2 className="t-titulo-medio">{s.nombre}</h2>}
              <Columna g={8}>
                {s.cambios.map((c, n) => (
                  <BloqueDeCambio key={n} {...c} />
                ))}
              </Columna>
            </section>
          ))}
          {!e.cambios.length && <p className="suave">[cambios]</p>}
          {anterior && (
            <Fila
              reparte="space-between"
              alinea="flex-end"
              className="entrada-anterior"
            >
              <Columna>
                <span className="t-dato suave">
                  Entrada anterior, {anterior.version}
                </span>
                <b className="t-subtitulo">{anterior.titulo}</b>
              </Columna>
              <EnlaceRosa to={`/cronica/${encodeURIComponent(anterior.version)}`}>
                Leer {anterior.version}
              </EnlaceRosa>
            </Fila>
          )}
        </Columna>
      </div>
    </>
  )
}
