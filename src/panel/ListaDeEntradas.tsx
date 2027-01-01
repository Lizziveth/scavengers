import { useState } from 'react'
import { Link } from 'react-router'
import type { Entrada } from '../lib/cronica/tipos.ts'
import { fechaCorta } from '../lib/fecha.ts'
import { useWiki } from '../lib/wiki.ts'
import { Columna } from '../piezas/Caja.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import './FilaDeMecanica.css'
export function ListaDeEntradas({ entradas }: { entradas: Entrada[] }) {
  const { borra } = useWiki('cronica')
  const [sobra, setSobra] = useState<Entrada | null>(null)
  if (!entradas.length) return null
  return (
    <Columna g={16} className="margen" style={{ paddingTop: 72 }}>
      <h2 className="t-titulo-medio">Todas las entradas</h2>
      <div>
        {entradas.map((e) => (
          <div key={e.id} className="fila-mecanica">
            <span className="nombre t-boton">
              {fechaCorta(e.fecha)}
              {!e.publicada && <Badge>Borrador</Badge>}
              {e.automatica && <Badge>Automática</Badge>}
            </span>
            <span className="cambio">{e.titulo}</span>
            <Link className="accion" to={`/panel?entrada=${e.id}`}>
              Editar<span className="solo-lector"> {e.titulo}</span>
            </Link>
            <Accion onClick={() => setSobra(e)}>
              Borrar<span className="solo-lector"> {e.titulo}</span>
            </Accion>
          </div>
        ))}
      </div>
      {sobra && (
        <Confirmar
          titulo="Borrar entrada"
          texto={`Se pierde «${sobra.titulo}» con todos sus cambios. No se deshace.`}
          boton="Borrar entrada"
          confirma={() => borra(sobra.id, sobra.titulo)}
          cierra={() => setSobra(null)}
        />
      )}
    </Columna>
  )
}
