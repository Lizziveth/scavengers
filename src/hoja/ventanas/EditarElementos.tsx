import { useState } from 'react'
import { nombreDeElemento } from '../../lib/elementos.ts'
import { elegibles } from '../../lib/hoja/elementalista.ts'
import { comoAjustes, elementosDe } from '../../lib/hoja/elementos.ts'
import { useUsos } from '../../lib/mecanicas/usos.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Ajustes, Hoja } from '../../lib/hoja/tipos.ts'
import { useQuien } from '../../lib/quien.ts'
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
  const { esGM } = useQuien()
  const { data: todos = [] } = useOrigenes()
  const { usos } = useUsos()
  const e = elegibles(hoja, todos, suyos, esGM, usos)
  const soloGM = e.soloGM ? '. Hasta que evolucione, solo las ve el GM' : ''
  const p = { elegidos: suyos, cambia: setSuyos }
  return (
    <Ventana titulo="Elementos" cierra={cierra} ancho={864} className="de-elementos">
      <Columna g={16}>
        {e.naturales.length > 0 && (
          <EligeElementos titulo="Naturales" lista={e.naturales} {...p} />
        )}
        {e.otros.length > 0 && <EligeElementos titulo="Otros" lista={e.otros} {...p} />}
        {e.fusiones.length > 0 && (
          <EligeElementos
            titulo={`Fusiones de los que tiene${soloGM}`}
            lista={e.fusiones}
            {...p}
          />
        )}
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
              // Los que el GM ha quitado no se ven, pero no se pierden
              guarda(comoAjustes([...suyos, ...(hoja.sinUso ?? [])]))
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
