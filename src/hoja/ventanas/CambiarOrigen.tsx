import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import {
  cambiaPrincipal,
  caminosDeClase,
  esAutomatica,
  mismosNumeros,
} from '../../lib/hoja/evolucion.ts'
import { camino } from '../../lib/hoja/familias.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { GODLIKE } from '../../lib/mecanicas/arbol.ts'
import type { Hoja, Origen } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = { hoja: Hoja; suyo: Hoja['origenes'][number]; cierra: () => void }
export function CambiarOrigen({ hoja, suyo, cierra }: Props) {
  const { origen } = suyo
  const { cambiaOrigen, quitaOrigen, contrarresta, hacePrincipal } = useAcciones(hoja)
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
  const caminos = caminosDeClase(hoja, todos)
  const [principal = []] = caminos
  const suyoEs = caminos.find((c) => c.at(-1)?.id === origen.id)
  const esPrincipal = suyoEs === principal
  const automatica = esAutomatica(hoja, principal)
  // Vuelve a contar con lo que dice ahora Mecánicas
  const alDia = suyoEs && cambiaPrincipal(hoja, principal, suyoEs)
  const igual = !alDia || mismosNumeros(hoja, alDia)
  function quita() {
    // Si se va la principal, la siguiente ocupa su sitio
    const siguiente = caminos.find((c) => c !== suyoEs)
    const cambia = suyoEs && esPrincipal
    return quitaOrigen(
      origen,
      cambia ? cambiaPrincipal(hoja, principal, siguiente) : null,
    )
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
      {suyoEs && alDia && (caminos.length > 1 || (automatica && !igual)) && (
        <Columna g={8}>
          <p className="t-dato suave">
            {esPrincipal
              ? 'Es la clase principal: de ella salen la base, la Vida y el SP de cada nivel y los bonos.'
              : `La principal es ${principal.at(-1)?.nombre}. Solo una da la base, la Vida, el SP y los bonos.`}
            {!esPrincipal &&
              !automatica &&
              ' Los números de esta hoja están puestos a mano: revísalos después en Ajustes de la hoja.'}
          </p>
          {(!esPrincipal || (automatica && !igual)) && (
            <div>
              <Boton
                onClick={async () => (await hacePrincipal(origen, alDia)) && cierra()}
              >
                {esPrincipal ? 'Poner al día con Mecánicas' : 'Hacerla principal'}
              </Boton>
            </div>
          )}
        </Columna>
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
