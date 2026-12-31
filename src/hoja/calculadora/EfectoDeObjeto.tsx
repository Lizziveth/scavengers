import { useState } from 'react'
import type { Modificador } from '../../lib/calculadora/tipos.ts'
import { useCalculadora } from '../../lib/calculadora/useCalculadora.ts'
import type { Hoja, Objeto } from '../../lib/hoja/tipos.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { EditarModificador } from '../ventanas/EditarModificador.tsx'
import { FilaDeModificador } from './FilaDeModificador.tsx'
export function EfectoDeObjeto({ hoja, objeto }: { hoja: Hoja; objeto: Objeto }) {
  const c = useCalculadora(hoja)
  const [abierto, setAbierto] = useState<Modificador | 'nuevo' | null>(null)
  const suyos = c.mods.filter((m) => m.objeto_id === objeto.id)
  return (
    <Columna>
      <Fila reparte="space-between">
        <h3 className="t-boton">Efecto que se enciende</h3>
        <Accion onClick={() => setAbierto('nuevo')}>+ Crear modificador</Accion>
      </Fila>
      <p className="t-dato suave">
        Para lo que solo suma a ratos, como Anillos de Tinlin.
      </p>
      {suyos.length > 0 && (
        <div style={{ paddingTop: 8 }}>
          {suyos.map((m) => (
            <FilaDeModificador
              key={m.id}
              entero
              c={c}
              m={m}
              abre={() => setAbierto(m)}
            />
          ))}
        </div>
      )}
      {abierto && (
        <EditarModificador
          c={c}
          m={abierto === 'nuevo' ? undefined : abierto}
          objeto={objeto}
          cierra={() => setAbierto(null)}
        />
      )}
    </Columna>
  )
}
