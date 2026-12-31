import { useEffect } from 'react'
import { useBlocker } from 'react-router'
import { Boton } from './Boton.tsx'
import { PieDeVentana, Ventana } from './Ventana.tsx'
/** hay: función que dice si quedan cambios sin guardar en este momento */
export function SinGuardar({ hay }: { hay: () => boolean }) {
  const bloqueo = useBlocker(hay)
  useEffect(() => {
    const alCerrar = (e: BeforeUnloadEvent) => hay() && e.preventDefault()
    window.addEventListener('beforeunload', alCerrar)
    return () => window.removeEventListener('beforeunload', alCerrar)
  }, [hay])
  if (bloqueo.state !== 'blocked') return null
  return (
    <Ventana
      titulo="Hay cambios sin guardar"
      cierra={() => bloqueo.reset()}
      ancho={464}
    >
      <p>Si sales ahora, se pierde lo que has cambiado en esta página.</p>
      <PieDeVentana>
        <Boton onClick={() => bloqueo.proceed()}>Salir sin guardar</Boton>
        <Boton tipo="primario" onClick={() => bloqueo.reset()}>
          Seguir editando
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
