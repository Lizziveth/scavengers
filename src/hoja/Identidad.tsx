import { elementosDe } from '../lib/hoja/elementos.ts'
import { CORTOS, LARGOS } from '../lib/hoja/identidad.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Cancion } from './Cancion.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { EnlaceRosa } from '../piezas/Enlace.tsx'
export function Identidad({ hoja, puede }: { hoja: Hoja; puede: boolean }) {
  const { identidad } = hoja
  const vacia = !Object.keys(identidad).length
  // Si lo escrito no es ninguno de los que tienen pieza, que no se pierda
  const escritos = elementosDe(hoja).length ? '' : identidad.elementos
  const valor = (clave: string, nombre: string) =>
    identidad[clave] || (vacia ? '—' : `[${nombre.toLowerCase()}]`)
  return (
    <Columna g={16}>
      <Fila reparte="space-between">
        <h2 className="t-subtitulo">Identidad</h2>
        {vacia && puede && <EnlaceRosa to="?editar">Editar</EnlaceRosa>}
      </Fila>
      <Columna g={8}>
        {CORTOS.map(([clave, nombre]) => (
          <Dato key={clave} nombre={nombre}>
            {valor(clave, nombre)}
          </Dato>
        ))}
        {vacia &&
          LARGOS.map(([clave, nombre]) => (
            <Dato key={clave} nombre={nombre}>
              —
            </Dato>
          ))}
      </Columna>
      {!vacia && (
        <Columna g={12} style={{ paddingTop: 8 }}>
          {escritos && (
            <Dato nombre="Elementos" largo>
              {escritos}
            </Dato>
          )}
          {LARGOS.map(([clave, nombre]) => (
            <Dato key={clave} nombre={nombre} largo>
              {clave === 'soundtrack' && identidad[clave] ? (
                <Cancion key={identidad[clave]} texto={identidad[clave]} />
              ) : (
                valor(clave, nombre)
              )}
            </Dato>
          ))}
        </Columna>
      )}
    </Columna>
  )
}
