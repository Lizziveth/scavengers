import { useState, type ChangeEvent } from 'react'
import { subirImagen } from './imagen.ts'
/** Sube el archivo elegido y dice cómo va */
export function useSubida(alSubir: (direccion: string) => void) {
  const [estado, setEstado] = useState<'' | 'subiendo' | 'grande' | 'fallo'>('')
  async function elige(e: ChangeEvent<HTMLInputElement>) {
    const archivo = e.target.files?.[0]
    e.target.value = ''
    if (!archivo) return
    setEstado('subiendo')
    try {
      alSubir(await subirImagen(archivo))
      setEstado('')
    } catch (error) {
      const pesa = error instanceof Error && error.message === 'grande'
      setEstado(pesa ? 'grande' : 'fallo')
    }
  }
  return { estado, elige }
}
