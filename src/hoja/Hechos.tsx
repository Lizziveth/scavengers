import { useEffect, useRef } from 'react'
import { Link } from 'react-router'
import type { TextoDeHoja } from '../lib/hoja/textos.ts'
import { Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
import { Pulsable } from '../piezas/Pulsable.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import '../piezas/Papel.css'
import './Hechos.css'
type Props = {
  lista: TextoDeHoja[]
  /** El que se está leyendo al lado */
  abierto?: TextoDeHoja
  edita?: (t: TextoDeHoja) => void
}
/** Lo que ha pasado, de lo último a lo primero. El último lleva el remache rosa.
 * Los que tienen descripción se abren al lado, como una nota */
export function Hechos({ lista, abierto, edita }: Props) {
  if (!lista.length) return <p className="suave">[hechos]</p>
  return (
    <ol className="hechos">
      {lista.map((h, i) => {
        const cuando = h.contenido && (
          <span className="t-dato suave">{h.contenido}</span>
        )
        return (
          <li key={h.id}>
            <Rombo color={i ? 'var(--laton)' : 'var(--runa)'} />
            {h.datos.descripcion ? (
              <div>
                {cuando}
                <Link
                  to={`?hecho=${h.id}`}
                  preventScrollReset
                  aria-current={h === abierto ? 'true' : undefined}
                >
                  {h.titulo}
                </Link>
              </div>
            ) : (
              <Pulsable nombre={`Editar ${h.titulo}`} edita={edita && (() => edita(h))}>
                {cuando}
                <span>{h.titulo}</span>
              </Pulsable>
            )}
          </li>
        )
      })}
    </ol>
  )
}
/** Un hecho con su descripción, en el mismo papel que las notas */
export function HechoAbierto({ h, edita }: { h: TextoDeHoja; edita?: () => void }) {
  const suyo = useRef<HTMLElement>(null)
  // En el móvil sale debajo de la lista, y en una lista larga queda arriba
  useEffect(() => {
    const arriba = suyo.current?.getBoundingClientRect().top ?? 0
    if (arriba < 0 || arriba > innerHeight * 0.7) suyo.current?.scrollIntoView()
  }, [h.id])
  return (
    <article className="hecho-abierto" ref={suyo}>
      {h.contenido && <p className="suave">{h.contenido}</p>}
      <Fila reparte="space-between" alinea="baseline" g={16}>
        <h2 className="t-titulo-medio">{h.titulo}</h2>
        {edita && <Accion onClick={edita}>Editar</Accion>}
      </Fila>
      <div className="papel">
        <Prosa relato>{h.datos.descripcion ?? ''}</Prosa>
      </div>
    </article>
  )
}
