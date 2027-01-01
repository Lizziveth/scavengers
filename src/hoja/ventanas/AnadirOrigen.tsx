import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { NATURALES } from '../../lib/elementos.ts'
import { esElementalista, leToca } from '../../lib/hoja/elementalista.ts'
import { comoAjustes, elementosDe } from '../../lib/hoja/elementos.ts'
import { caminosDeClase, evoluciona, primeraClase } from '../../lib/hoja/evolucion.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useHabilidadesDe, useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Hoja, Origen } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { EligeElementos } from '../../piezas/Elemento.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
import { BonosDeClase, FaltaEnMecanicas } from './BonosDeClase.tsx'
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
  const suCamino = elegido ? camino(elegido, todos) : []
  const { data: deLaClase } = useHabilidadesDe(suCamino.map((o) => o.id))
  // A un elementalista solo le llegan las de sus elementos
  const porElementos = esElementalista(suCamino)
  const [inicial, setInicial] = useState<string[]>([])
  const suyos = elementosDe(hoja)
  const pideElemento = porElementos && !suyos.length
  const habilidades = porElementos
    ? deLaClase?.filter((h) => leToca(h, pideElemento ? inicial : suyos))
    : deLaClase
  const [etiqueta, vacio] = TEXTOS[tipo]
  // Solo la clase principal da la base, la Vida, el SP y los bonos
  const pasos = elegido?.tipo === 'clase' ? camino(elegido, todos) : []
  const antes = caminosDeClase(hoja, todos)[0] ?? []
  const principal = antes.at(-1)
  const cuenta = !principal || pasos.includes(principal)
  const nuevos = pasos.filter((o) => !antes.includes(o))
  function numeros() {
    if (!pasos.length) return null
    if (!principal) return primeraClase(hoja, pasos, hoja.nivel)
    if (cuenta) return evoluciona(hoja, antes, pasos)
    return { ...hoja, ajustes: { ...hoja.ajustes, principal: principal.slug } }
  }
  async function anade() {
    if (!elegido) return
    setGuardando(true)
    const suyo = numeros()
    const conElemento = suyo &&
      pideElemento && {
        ...suyo,
        ajustes: { ...suyo.ajustes, ...comoAjustes(inicial) },
      }
    if (await anadeOrigen(elegido, conElemento || suyo)) cierra()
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
      {pideElemento && (
        <EligeElementos
          titulo="Elemento inicial"
          lista={NATURALES}
          elegidos={inicial}
          cambia={setInicial}
          soloUno
        />
      )}
      {pasos.length > 0 && !cuenta && (
        <p className="t-dato suave">
          No suma Vida, SP ni bonos. Solo los da la clase principal: {principal.nombre}.
        </p>
      )}
      {cuenta && (
        <>
          <BonosDeClase pasos={nuevos} />
          <FaltaEnMecanicas pasos={nuevos} />
        </>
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
          disabled={!elegido || (pideElemento && !inicial.length)}
          onClick={anade}
          cargando={guardando && 'Añadiendo…'}
        >
          {elegido ? `Añadir ${elegido.nombre}` : 'Añadir'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
