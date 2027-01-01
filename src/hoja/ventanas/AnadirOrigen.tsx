import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useHabilidadesDe, useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Hoja, Origen } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const TEXTOS = {
  clase: ['Clase', 'Elige una clase'],
  raza: ['Raza', 'Elige una raza'],
  poder: ['Poder', 'Elige un poder'],
}
type Props = { hoja: Hoja; tipo: Origen['tipo']; cierra: () => void }
export function AnadirOrigen({ hoja, tipo, cierra }: Props) {
  const { data: todos = [] } = useOrigenes()
  const { anadeOrigen } = useAcciones(hoja)
  const [slug, setSlug] = useState('')
  const [guardando, setGuardando] = useState(false)
  const tiene = new Set(
    hoja.origenes.flatMap(({ origen }) => camino(origen, todos).map((o) => o.id)),
  )
  const elegibles = todos.filter(
    (o) => o.tipo === tipo && !tiene.has(o.id) && o.slug !== 'sin-clase',
  )
  const elegido = elegibles.find((o) => o.slug === slug)
  const { data: habilidades } = useHabilidadesDe(
    elegido ? camino(elegido, todos).map((o) => o.id) : [],
  )
  const [etiqueta, vacio] = TEXTOS[tipo]
  async function anade() {
    if (!elegido) return
    setGuardando(true)
    if (await anadeOrigen(elegido)) cierra()
    setGuardando(false)
  }
  return (
    <Ventana titulo={`Añadir ${tipo}`} cierra={cierra}>
      <Selector
        etiqueta={etiqueta}
        vacio={vacio}
        value={slug}
        onChange={(e) => setSlug(e.target.value)}
        opciones={elegibles.map((o) => [o.slug, o.nombre] as const)}
      />
      {elegido && habilidades && (
        <Columna g={8}>
          <p className="t-dato suave">
            {habilidades.length
              ? `Llegan ${habilidades.length} habilidades a la hoja, de solo lectura`
              : 'Todavía no tiene habilidades en Mecánicas'}
          </p>
          {habilidades.length > 0 && (
            <ul className="lista-hundida">
              {habilidades.map((h) => (
                <li key={h.id}>
                  <Chip tipo={h.tipo} texto={h.nombre} />
                </li>
              ))}
            </ul>
          )}
        </Columna>
      )}
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton
          tipo="primario"
          disabled={!elegido}
          onClick={anade}
          cargando={guardando && 'Añadiendo…'}
        >
          {elegido ? `Añadir ${elegido.nombre}` : 'Añadir'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
