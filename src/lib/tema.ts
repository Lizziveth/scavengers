import { useEffect, useState } from 'react'
import { useAvisar } from './avisos.ts'
import { useQuien } from './quien.ts'
import { supabase } from './supabase.ts'
import { TEMAS, type Tema } from './tipos.ts'
function guardado(): Tema {
  try {
    const t = localStorage.getItem('tema')
    return TEMAS.find((x) => x === t) ?? 'morado'
  } catch {
    return 'morado'
  }
}
export function useTema() {
  const { perfil } = useQuien()
  const avisar = useAvisar()
  const [elegido, setElegido] = useState<Tema | null>(null)
  const tema = elegido ?? perfil?.tema ?? guardado()
  useEffect(() => {
    const raiz = document.documentElement
    raiz.dataset.tema = tema
    // La barra de arriba del móvil, del color del fondo
    document
      .querySelector('meta[name="theme-color"]')
      ?.setAttribute('content', getComputedStyle(raiz).getPropertyValue('--fondo'))

    try {
      localStorage.setItem('tema', tema)
    } catch {}
  }, [tema])
  async function elige(nuevo: Tema) {
    setElegido(nuevo)
    if (!perfil) return
    const { error } = await supabase
      .from('perfiles')
      .update({ tema: nuevo })
      .eq('id', perfil.id)
    if (error) avisar({ tipo: 'mal', texto: 'El color no se ha guardado en tu cuenta' })
  }
  return { tema, elige }
}
