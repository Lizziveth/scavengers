import { useState } from 'react'
import { Boton } from './Boton.tsx'
import { PieDeVentana, Ventana } from './Ventana.tsx'
type Props = {
  titulo: string
  texto: string
  /** el texto del coso de boton*/
  boton: string
  confirma: () => Promise<unknown> | void
  cierra: () => void
}
export function Confirmar({ titulo, texto, boton, confirma, cierra }: Props) {
  const [borrando, setBorrando] = useState(false)
  async function sigue() {
    setBorrando(true)
    await confirma()
    cierra()
  }
  return (
    <Ventana titulo={titulo} cierra={cierra} ancho={464}>
      <p>{texto}</p>
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton tipo="primario" onClick={sigue} cargando={borrando && 'Borrando…'}>
          {boton}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
