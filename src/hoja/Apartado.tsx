import { useState, type ReactNode } from 'react'
import { enDos } from '../lib/mecanicas/letras.ts'
import type { TextoDeHoja } from '../lib/hoja/textos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Pulsable } from '../piezas/Pulsable.tsx'
import './Apartado.css'
type PropsApartado = {
  titulo: string
  anade?: () => void
  /** Separación entre el título y la lista */
  g?: number
  children: ReactNode
}
/** Un título, + Añadir a la derecha y lo que haya debajo */
export function Apartado({ titulo, anade, g = 8, children }: PropsApartado) {
  return (
    <Columna g={g}>
      <Fila reparte="space-between" style={{ minHeight: 32 }}>
        <h2 className="t-subtitulo">{titulo}</h2>
        {anade && (
          <Accion aria-label={`Añadir a ${titulo}`} onClick={anade}>
            + Añadir
          </Accion>
        )}
      </Fila>
      {children}
    </Columna>
  )
}
type PropsLista = {
  lista: TextoDeHoja[]
  /** Cuántos se ven antes de pulsar Ver los 43 aliados */
  hasta?: number
  /** aliados, lugares… */
  que: string
  enColumnas?: boolean
  /** Lo que se lee si uno no dice nada: [parentesco] */
  falta?: string
  edita?: (t: TextoDeHoja) => void
}
/** Nombres con su dato al lado. Si no cabe en una línea, el dato va debajo */
export function ListaDeTextos(p: PropsLista) {
  const { lista, hasta = Infinity, que, enColumnas, falta = '', edita } = p
  const [todo, setTodo] = useState(false)
  const vistos = todo ? lista : lista.slice(0, hasta)
  if (!lista.length) return <p className="suave">[{que}]</p>
  const columna = (cuales: TextoDeHoja[], i: number) => (
    <Columna g={8} key={i} style={{ minWidth: 0 }}>
      {cuales.map((t) => {
        const dato = t.contenido || falta
        return (
          <Pulsable
            key={t.id}
            nombre={`Editar ${t.titulo}`}
            edita={edita && (() => edita(t))}
          >
            {dato ? (
              <Dato nombre={t.titulo} largo={t.titulo.length + dato.length > 36}>
                {dato}
              </Dato>
            ) : (
              t.titulo
            )}
          </Pulsable>
        )
      })}
    </Columna>
  )
  return (
    <>
      <div className={enColumnas ? 'textos-en-dos' : undefined}>
        {(enColumnas ? enDos(vistos) : [vistos]).map(columna)}
      </div>
      {lista.length > hasta && (
        <Accion style={{ alignSelf: 'flex-start' }} onClick={() => setTodo(!todo)}>
          {todo ? 'Ver menos' : `Ver los ${lista.length} ${que}`}
        </Accion>
      )}
    </>
  )
}
