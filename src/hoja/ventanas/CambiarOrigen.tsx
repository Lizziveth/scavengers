import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { pierdeClases } from '../../lib/hoja/evolucion.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { GODLIKE } from '../../lib/mecanicas/arbol.ts'
import type { Hoja, Origen } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Fila } from '../../piezas/Caja.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = { hoja: Hoja; suyo: Hoja['origenes'][number]; cierra: () => void }
export function CambiarOrigen({ hoja, suyo, cierra }: Props) {
  const { origen } = suyo
  const { cambiaOrigen, quitaOrigen, contrarresta } = useAcciones(hoja)
  const { data: todos = [] } = useOrigenes()
  const [contra, setContra] = useState('')
  const esDeAnti = (o: Origen) =>
    camino(o, todos).some((paso) => paso.slug === 'anti-class')
  const esAnti = esDeAnti(origen)
  // Anti-clase llega a las clases base. Con cada evolución, a una más
  const llega = camino(origen, todos).length
  const clases = todos.filter(
    (o) =>
      o.tipo === 'clase' &&
      o.nivel < GODLIKE &&
      !esDeAnti(o) &&
      camino(o, todos).length <= llega,
  )
  const [nivel, setNivel] = useState(suyo.nivel)
  const [experiencia, setExperiencia] = useState(suyo.experiencia)
  const [quitando, setQuitando] = useState(false)
  function quita() {
    // Lo que comparte con otra clase de la hoja se queda
    const otras = hoja.origenes.filter((o) => o.origen.id !== origen.id)
    const siguen = new Set(
      otras.flatMap((o) => camino(o.origen, todos).map((p) => p.id)),
    )
    const sobran = camino(origen, todos).filter((p) => !siguen.has(p.id))
    const suma = sobran.some((p) => hoja.ajustes.evos?.[p.slug])
    return quitaOrigen(origen, suma ? pierdeClases(hoja, sobran) : null)
  }
  if (quitando) {
    return (
      <Confirmar
        titulo={`Quitar ${origen.nombre}`}
        texto="Se van su nivel, sus habilidades y sus fits. En Mecánicas sigue todo."
        boton={`Quitar ${origen.nombre}`}
        confirma={quita}
        cierra={cierra}
      />
    )
  }
  return (
    <Ventana titulo={origen.nombre} cierra={cierra}>
      {origen.tipo !== 'poder' && (
        <Fila g={16}>
          <CampoNumero
            etiqueta="Nivel"
            valor={nivel}
            cambia={(n) => {
              // En un nivel nuevo se empieza sin experiencia
              setNivel(n)
              setExperiencia(n === suyo.nivel ? suyo.experiencia : 0)
            }}
          />
          <CampoNumero
            etiqueta="Experiencia"
            valor={experiencia}
            cambia={setExperiencia}
          />
        </Fila>
      )}
      {esAnti && (
        <Fila g={16} alinea="flex-end">
          <Selector
            etiqueta="Contrarrestar otra clase"
            vacio="Elige una clase"
            opciones={clases
              .toSorted((a, b) => a.nombre.localeCompare(b.nombre, 'es'))
              .map((o) => [String(o.id), o.nombre] as const)}
            value={contra}
            onChange={(e) => setContra(e.target.value)}
          />
          <Boton
            disabled={!contra}
            onClick={async () => {
              const elegida = clases.find((o) => String(o.id) === contra)
              if (elegida && (await contrarresta(elegida))) cierra()
            }}
          >
            Añadir sus contras
          </Boton>
        </Fila>
      )}
      <PieDeVentana>
        <Boton onClick={() => setQuitando(true)}>Quitar de la hoja</Boton>
        {origen.tipo !== 'poder' && (
          <Boton
            tipo="primario"
            onClick={async () => {
              const nuevo = Math.max(1, Math.round(nivel))
              if (await cambiaOrigen(suyo, { nivel: nuevo, experiencia })) cierra()
            }}
          >
            Guardar {origen.nombre}
          </Boton>
        )}
      </PieDeVentana>
    </Ventana>
  )
}
