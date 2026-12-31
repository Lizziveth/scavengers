import type { ChangeEvent, CSSProperties } from 'react'
import { useSubida } from '../lib/subida.ts'
import { Rombo } from './Rombo.tsx'
import '../hoja/Retrato.css'
type PropsArchivo = {
  nombre: string
  elige: (e: ChangeEvent<HTMLInputElement>) => void
}
/** El selector de archivos del navegador, escondido. Se abre pulsando su etiqueta */
export function Archivo({ nombre, elige }: PropsArchivo) {
  return (
    <input
      type="file"
      accept="image/*"
      aria-label={nombre}
      className="solo-lector"
      onChange={elige}
    />
  )
}
type Props = {
  alSubir: (direccion: string) => void
  imagen?: string | null
  /** Subir retrato, Subir escena… */
  texto?: string
  arco?: boolean
  /** El rombo del hueco grande. Los arcos ya lo llevan */
  rombo?: boolean
  estilo: CSSProperties
}
export function SubeImagen(p: Props) {
  const { alSubir, imagen, texto, arco = true, rombo = arco, estilo } = p

  const { estado, elige } = useSubida(alSubir)
  const nombre = texto ?? 'Subir imagen'
  const forma = arco ? '' : 'rectangulo'
  if (imagen && !estado) {
    return (
      <label
        className={`retrato f-nicho ${forma}`}
        style={estilo}
        title="Cambiar imagen"
      >
        <img src={imagen} alt="" />
        <Archivo nombre="Cambiar imagen" elige={elige} />
      </label>
    )
  }
  const mal = estado === 'grande' || estado === 'fallo'
  const clase = `retrato vacio ${forma} ${mal ? 'con-error' : ''}`
  return (
    <label className={clase} style={estilo} aria-live="polite">
      {rombo && Number(estilo.width) > 112 && (
        <Rombo lado={34} color="none" borde="var(--laton)" />
      )}
      {estado === 'subiendo' && 'Subiendo…'}
      {estado === 'grande' && '! Pesa demasiado, prueba otra'}
      {estado === 'fallo' && '! No se ha podido subir'}
      {!estado && nombre}
      <Archivo nombre={nombre} elige={elige} />
    </label>
  )
}
