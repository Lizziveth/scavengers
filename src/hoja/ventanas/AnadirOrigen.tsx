import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { caminosDeClase, ganaClases } from '../../lib/hoja/evolucion.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useHabilidadesDe, useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Hoja, Origen } from '../../lib/hoja/tipos.ts'
import { listaDeBonos } from '../../lib/mecanicas/bonos.ts'
import { conSigno } from '../../lib/numeros.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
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
  const [suma, setSuma] = useState<boolean | null>(null)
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
  // Solo un camino da Vida, SP y bonos. El de las demás clases no cuenta
  const pasos = elegido?.tipo === 'clase' ? camino(elegido, todos) : []
  const nuevos = pasos.filter((o) => !tiene.has(o.id))
  const principal = caminosDeClase(hoja, todos)[0]?.[0]
  const cuenta = suma ?? (!principal || principal.slug === pasos[0]?.slug)
  const sinBonos = nuevos.filter((o) => o.nivel && !o.bonos).map((o) => o.nombre)
  const conBonos = nuevos.filter((o) => o.bonos)
  async function anade() {
    if (!elegido) return
    setGuardando(true)
    const ajustes = {
      ...hoja.ajustes,
      principal: hoja.ajustes.principal ?? (principal ?? pasos[0])?.slug,
    }
    const numeros = ganaClases({ ...hoja, ajustes }, cuenta ? nuevos : [])
    if (await anadeOrigen(elegido, pasos.length ? numeros : null)) cierra()
    setGuardando(false)
  }
  return (
    <Ventana titulo={`Añadir ${tipo}`} cierra={cierra}>
      <Selector
        etiqueta={etiqueta}
        vacio={vacio}
        value={slug}
        onChange={(e) => {
          setSlug(e.target.value)
          setSuma(null)
        }}
        opciones={elegibles.map((o) => [o.slug, o.nombre] as const)}
      />
      {nuevos.some((o) => o.nivel) && (
        <Columna g={8}>
          <Fila g={16}>
            <Interruptor nombre="Sumar sus bonos" encendido={cuenta} cambia={setSuma} />
            <span>Sumar sus bonos</span>
          </Fila>
          {conBonos.map((o) => (
            <p key={o.id} className="t-dato suave">
              {o.nombre}:{' '}
              {listaDeBonos(o.bonos ?? {})
                .map(([s, n]) => `${typeof n === 'number' ? conSigno(n) : n} ${s}`)
                .join(', ')}
            </p>
          ))}
          {sinBonos.length > 0 && (
            <p className="t-dato suave">
              En la wiki faltan los bonos de {sinBonos.join(', ')}.
            </p>
          )}
          {!cuenta && principal && (
            <p className="t-dato suave">Solo cuentan los de {principal.nombre}.</p>
          )}
        </Columna>
      )}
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
