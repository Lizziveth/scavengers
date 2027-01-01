import { useState } from 'react'
import { Retrato } from '../hoja/Retrato.tsx'
import type { EnLista } from '../lib/hoja/lista.ts'
import { maximo } from '../lib/hoja/stats.ts'
import { porRecientes } from '../lib/recientes.ts'
import { Barra } from '../piezas/Barra.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { Icono } from '../piezas/Icono.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './TusPersonajes.css'
/** Con más de estos, en vez de remaches sale 2 de 8 */
const REMACHES = 6
export function TusPersonajes({ personajes }: { personajes: EnLista[] }) {
  // El orden se decide al entrar: no baila mientras se mira
  const [orden] = useState(() => porRecientes(personajes).map((p) => p.slug))
  const suyos = orden.flatMap((s) => personajes.find((p) => p.slug === s) ?? [])
  const [cual, setCual] = useState(0)
  const [desde, setDesde] = useState<number | null>(null)
  const total = suyos.length
  const p = suyos[cual]
  if (!p) return null
  const { vida, sp } = p.recursos
  const mueve = (pasos: number) => setCual((cual + pasos + total) % total)
  /** En el móvil, deslizar el dedo también cambia */
  function suelta(x: number) {
    const recorrido = x - (desde ?? x)
    if (total > 1 && Math.abs(recorrido) > 48) mueve(recorrido > 0 ? -1 : 1)
    setDesde(null)
  }
  return (
    <section
      className="tus-personajes"
      aria-label="Tus personajes"
      onTouchStart={(e) => setDesde(e.touches[0].clientX)}
      onTouchEnd={(e) => suelta(e.changedTouches[0].clientX)}
    >
      <h2 className="t-subtitulo">Tu personaje</h2>
      <div key={p.slug} className="quien-sale" aria-live="polite">
        <Fila g={24} alinea="flex-end">
          <Retrato imagen={p.imagen} nombre="" ancho={112} alto={152} />
          <Columna g={8} llena>
            <Columna>
              <b className="t-boton">{p.nombre}</b>
              <span className="t-dato suave">
                {p.titulo ?? '[título]'}, nivel {p.nivel}
              </span>
            </Columna>
            <Barra
              tamano="mini"
              tipo="vida"
              nombre="Vida"
              ahora={vida?.ahora ?? 0}
              max={maximo(p, 'vida')}
            />
            <Barra
              tamano="mini"
              tipo="sp"
              nombre={sp?.nombre ?? 'SP'}
              ahora={sp?.ahora ?? 0}
              max={maximo(p, 'sp')}
            />
          </Columna>
        </Fila>
      </div>
      {total > 1 && (
        <div className="cambia-de-personaje">
          <button
            type="button"
            className="flecha"
            aria-label="Personaje anterior"
            onClick={() => mueve(-1)}
          >
            <Icono nombre="derecha" />
          </button>
          <span className="remaches">
            {total > REMACHES && `${cual + 1} de ${total}`}
            {total <= REMACHES &&
              suyos.map((x, i) => (
                <Rombo
                  key={x.slug}
                  color={i === cual ? 'var(--runa)' : 'none'}
                  borde={i === cual ? undefined : 'var(--laton)'}
                />
              ))}
          </span>
          <button
            type="button"
            className="flecha"
            aria-label="Personaje siguiente"
            onClick={() => mueve(1)}
          >
            <Icono nombre="derecha" />
          </button>
        </div>
      )}
      <EnlaceBoton to={`/personajes/${p.slug}`} tipo="primario" ancho>
        Abrir tu hoja
      </EnlaceBoton>
    </section>
  )
}
