import { useRouteError } from 'react-router'
import { Boton } from '../piezas/Boton.tsx'
import { Columna } from '../piezas/Caja.tsx'
export default function AlgoFallo() {
  const error = useRouteError()
  console.error(error)
  return (
    <Columna g={24} className="margen" alinea="flex-start" style={{ paddingTop: 144 }}>
      <title>Algo ha fallado, Scavengers</title>
      <h1 className="t-titulo">Algo ha fallado</h1>
      <p className="t-lore suave" style={{ maxWidth: 560 }}>
        Tus datos guardados están a salvo. Recarga la página; si vuelve a pasar, avisa a
        tu GM de qué estabas haciendo.
      </p>
      <Boton tipo="primario" onClick={() => location.reload()}>
        Recargar la página
      </Boton>
    </Columna>
  )
}
