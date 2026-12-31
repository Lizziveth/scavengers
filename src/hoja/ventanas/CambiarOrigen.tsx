import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Fila } from '../../piezas/Caja.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = { hoja: Hoja; suyo: Hoja['origenes'][number]; cierra: () => void }
export function CambiarOrigen({ hoja, suyo, cierra }: Props) {
  const { origen } = suyo
  const { cambiaOrigen, quitaOrigen } = useAcciones(hoja)
  const [nivel, setNivel] = useState(suyo.nivel)
  const [experiencia, setExperiencia] = useState(suyo.experiencia)
  const [quitando, setQuitando] = useState(false)
  if (quitando) {
    return (
      <Confirmar
        titulo={`Quitar ${origen.nombre}`}
        texto="Se van su nivel, sus habilidades y sus fits. En Mecánicas sigue todo."
        boton={`Quitar ${origen.nombre}`}
        confirma={() => quitaOrigen(origen)}
        cierra={cierra}
      />
    )
  }
  return (
    <Ventana titulo={origen.nombre} cierra={cierra}>
      {origen.tipo !== 'poder' && (
        <Fila g={16}>
          <CampoNumero etiqueta="Nivel" valor={nivel} cambia={setNivel} />
          <CampoNumero
            etiqueta="Experiencia"
            valor={experiencia}
            cambia={setExperiencia}
          />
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
