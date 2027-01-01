import { useState } from 'react'
import {
  comoAjustes,
  elementosDe,
  NATURALES,
  nombreDeElemento,
  RAROS,
} from '../../lib/hoja/elementos.ts'
import type { Ajustes, Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { EligeElementos } from '../../piezas/Elemento.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = {
  hoja: Hoja
  guarda: (ajustes: Partial<Ajustes>) => void
  cierra: () => void
}
export function EditarElementos({ hoja, guarda, cierra }: Props) {
  const [suyos, setSuyos] = useState(() => elementosDe(hoja))
  const p = { elegidos: suyos, cambia: setSuyos }
  return (
    <Ventana titulo="Elementos" cierra={cierra}>
      <Columna g={16}>
        <EligeElementos titulo="Naturales" lista={NATURALES} {...p} />
        <EligeElementos titulo="Otros" lista={RAROS} {...p} />
        {suyos.length > 1 && (
          <Selector
            etiqueta="Elemento principal, el que tiene más alto"
            opciones={suyos.map((e) => [e, nombreDeElemento(e)] as const)}
            value={suyos[0]}
            onChange={({ target }) =>
              setSuyos([target.value, ...suyos.filter((e) => e !== target.value)])
            }
          />
        )}
        <PieDeVentana>
          <Boton onClick={cierra}>Cancelar</Boton>
          <Boton
            tipo="primario"
            onClick={() => {
              guarda(comoAjustes(suyos))
              cierra()
            }}
          >
            Guardar elementos
          </Boton>
        </PieDeVentana>
      </Columna>
    </Ventana>
  )
}
