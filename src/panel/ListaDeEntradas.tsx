import { useState } from 'react'
import { Link } from 'react-router'
import type { Entrada } from '../lib/cronica/tipos.ts'
import { fechaEnTitulo } from '../lib/fecha.ts'
import { useWiki } from '../lib/wiki.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Accion, EnlaceRosa } from '../piezas/Enlace.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import './FilaDeMecanica.css'
export function ListaDeEntradas({ entradas }: { entradas: Entrada[] }) {
  const { borra } = useWiki('cronica')
  const [sobra, setSobra] = useState<Entrada | null>(null)
  if (!entradas.length) return null
  return (
    <Columna g={16} className="margen" style={{ paddingTop: 72 }}>
      <Fila reparte="space-between">
        <h2 className="t-titulo-medio">Todas las entradas</h2>
        <EnlaceRosa to="/panel?entrada=nueva">+ Nueva entrada</EnlaceRosa>
      </Fila>
      <div>
        {entradas.map((e) => (
          <div key={e.id} className="fila-mecanica">
            <span className="nombre t-boton">
              {e.version}
              {!e.publicada && <Badge>Borrador</Badge>}
            </span>
            <span className="de suave">{fechaEnTitulo(e.fecha)}</span>
            <span className="cambio">{e.titulo}</span>
            <Link className="accion" to={`/panel?entrada=${e.id}`}>
              Editar<span className="solo-lector"> {e.version}</span>
            </Link>
            <Accion onClick={() => setSobra(e)}>
              Borrar<span className="solo-lector"> {e.version}</span>
            </Accion>
          </div>
        ))}
      </div>
      {sobra && (
        <Confirmar
          titulo={`Borrar ${sobra.version}`}
          texto={`Se pierde «${sobra.titulo}» con todos sus cambios. No se deshace.`}
          boton="Borrar entrada"
          confirma={() => borra(sobra.id, sobra.version)}
          cierra={() => setSobra(null)}
        />
      )}
    </Columna>
  )
}
