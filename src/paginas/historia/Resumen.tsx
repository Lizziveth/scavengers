import { useState } from 'react'
import { EditarPortada } from '../../historia/EditarPortada.tsx'
import { FilaDeSesion } from '../../historia/FilaDeSesion.tsx'
import { useMundo, usePortada, useSesiones } from '../../lib/historia/pedir.ts'
import { porClase } from '../../lib/historia/porClase.ts'
import type { DelMundo, Sesion } from '../../lib/historia/tipos.ts'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { useClasesYRazas, usePaginas, useRecuentos } from '../../lib/mecanicas/pedir.ts'
import { useQuien } from '../../lib/quien.ts'
import { Escenario } from '../../marco/TituloDePagina.tsx'
import { Pista } from '../../piezas/Barra.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion, EnlaceRosa } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Rombo } from '../../piezas/Rombo.tsx'
import './Resumen.css'
/** Lo último que ha pasado y, al final, hoy: la última sesión */
function LineaDeTiempo({ hitos, ultima }: { hitos: DelMundo[]; ultima?: Sesion }) {
  return (
    // Se desliza de lado: con tabindex, también con las flechas del teclado
    <ol className="hitos" tabIndex={0} aria-label="Línea de tiempo">
      {hitos.map((h) => (
        <li key={h.id}>
          <span className="t-subtitulo laton">
            {h.cuando ?? h.subtitulo ?? '[grupo]'}
          </span>
          <div className="raya">
            <Rombo />
            <i />
          </div>
          <span>{h.nombre}</span>
        </li>
      ))}
      <li className="hoy">
        <span className="t-subtitulo">Hoy</span>
        <div className="raya">
          <Rombo color="var(--runa)" />
          <i />
        </div>
        <span>{ultima?.titulo ?? '[última sesión]'}</span>
      </li>
    </ol>
  )
}
function EnCifras() {
  const { data: cuentas = [] } = useRecuentos()
  const { data: personajes = [] } = usePersonajes()
  const { data: origenes = [] } = useClasesYRazas()
  const cuantas = (que: string) => cuentas.find((c) => c.que === que)?.count ?? 0
  const clases = porClase(personajes, origenes)
  const max = clases[0]?.[1] ?? 1
  return (
    <Columna g={16}>
      <h2 className="t-subtitulo">En cifras</h2>
      <Columna g={8}>
        <Dato nombre="Clases">
          <b className="t-boton">{cuantas('clases')}</b>
        </Dato>
        <Dato nombre="Razas">
          <b className="t-boton">{cuantas('razas')}</b>
        </Dato>
        <Dato nombre="Estados alterados">
          <b className="t-boton">{cuantas('estado')}</b>
        </Dato>
      </Columna>
      <Columna g={12} style={{ paddingTop: 16 }}>
        <h3 className="t-dato suave">Personajes por clase</h3>
        {clases.map(([nombre, n]) => (
          <Fila key={nombre} g={12} className="barra-de-clase">
            <span className="suave">{nombre}</span>
            <Pista tipo="cuantos" ahora={n} max={max} nombre={nombre} alta />
            <b className="t-boton">{n}</b>
          </Fila>
        ))}
      </Columna>
    </Columna>
  )
}
export default function Resumen() {
  const { esGM } = useQuien()
  const { titulo, texto } = usePortada('portada-historia')
  const { data: portadas = [] } = usePaginas('portada')
  const { data: mundo = [] } = useMundo()
  const { data: sesiones, error, mutate } = useSesiones()
  const [edita, setEdita] = useState(false)
  const hitos = mundo.filter((c) => c.tipo === 'hito')
  const portada = portadas.find((p) => p.slug === 'portada-historia')
  return (
    <>
      <title>Historia, Scavengers</title>
      <Escenario alto={640} />
      <header className="portada-de-historia">
        <div className="margen">
          <h1 className="t-titulo">{titulo}</h1>
          <p className="t-lore">{texto}</p>
        </div>
        <Columna g={24} style={{ paddingTop: 16 }}>
          <Fila g={16} className="margen">
            <h2 className="t-subtitulo">Línea de tiempo</h2>
            <EnlaceRosa to="/historia/tiempo">Ver entera</EnlaceRosa>
            {esGM && portada && (
              <Accion onClick={() => setEdita(true)}>Editar portada</Accion>
            )}
          </Fila>
          <LineaDeTiempo hitos={hitos.slice(-6)} ultima={sesiones?.[0]} />
        </Columna>
      </header>
      <div className="margen cuerpo-del-resumen">
        <Columna g={16}>
          <Fila reparte="space-between">
            <h2 className="t-titulo-medio">Últimas sesiones</h2>
            <EnlaceRosa to="/historia/sesiones">Ver todas</EnlaceRosa>
          </Fila>
          <div>
            {error && <NoCarga que="las sesiones" reintenta={() => mutate()} />}
            {!sesiones && !error && <Cargando filas={3} />}
            {sesiones?.length === 0 && <Vacio>Todavía no se ha contado ninguna.</Vacio>}
            {sesiones?.slice(0, 3).map((s) => (
              <FilaDeSesion key={s.id} sesion={s} />
            ))}
          </div>
        </Columna>
        <EnCifras />
      </div>
      {edita && portada && (
        <EditarPortada portada={portada} cierra={() => setEdita(false)} />
      )}
    </>
  )
}
