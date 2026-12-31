import { useState } from 'react'
import { Link } from 'react-router'
import type { Entrada } from '../lib/cronica/tipos.ts'
import { fechaEnTitulo } from '../lib/fecha.ts'
import { Columna } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './Anteriores.css'
const CUANTAS = 3
/** Las entradas de antes, en una línea de tiempo */
export function Anteriores({ entradas }: { entradas: Entrada[] }) {
  const [todas, setTodas] = useState(false)
  if (!entradas.length) return null
  const vistas = todas ? entradas : entradas.slice(0, CUANTAS)
  return (
    <Columna g={24} className="anteriores">
      <h2 className="t-subtitulo">Anteriores</h2>
      <ol>
        {vistas.map((e) => (
          <li key={e.id}>
            <Rombo />
            <Columna g={4} alinea="flex-start" llena>
              <span className="t-dato suave">
                {e.version}, {fechaEnTitulo(e.fecha)}
              </span>
              <h3 className="t-subtitulo">{e.titulo}</h3>
              <span className="t-dato suave">{e.categoria ?? '[categoría]'}</span>
              <Link
                className="accion"
                to={`/cronica/${encodeURIComponent(e.version)}`}
                aria-label={`Leer cambios completos de ${e.version}`}
              >
                Leer cambios completos
              </Link>
            </Columna>
          </li>
        ))}
      </ol>
      {entradas.length > CUANTAS && (
        <Accion style={{ alignSelf: 'flex-start' }} onClick={() => setTodas(!todas)}>
          {todas ? 'Ver menos' : `Ver las ${entradas.length} anteriores`}
        </Accion>
      )}
    </Columna>
  )
}
