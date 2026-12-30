import { useEffect, useState } from 'react'
import { supabase } from './supabase.ts'
import type { Perfil } from './tipos.ts'
type Lectura = { usuario: string; perfil: Perfil | null }
export function useSesion() {
  // undefined: todavía no se sabe. null: no ha entrado nadie
  const [usuario, setUsuario] = useState<string | null | undefined>(undefined)
  const [lectura, setLectura] = useState<Lectura | null>(null)
  // visa al abrir la página, al entrar y al salir
  useEffect(() => {
    const { data } = supabase.auth.onAuthStateChange((_evento, sesion) => {
      setUsuario(sesion?.user.id ?? null)
    })
    return () => data.subscription.unsubscribe()
  }, [])
  // cuando hay usuario, pedir su fila de la tabla perfiles
  useEffect(() => {
    if (!usuario) return
    let vigente = true
    supabase
      .from('perfiles')
      .select('id, nombre, rol, activo, tema')
      .eq('id', usuario)
      .single<Perfil>()
      .then(({ data }) => {
        if (vigente) setLectura({ usuario, perfil: data })
      })
    return () => {
      vigente = false
    }
  }, [usuario])
  // resumir todo en un estado fácil de usar
  if (usuario === null) return { estado: 'fuera', perfil: null } as const
  if (!usuario || lectura?.usuario !== usuario) {
    return { estado: 'cargando', perfil: null } as const
  }
  if (!lectura.perfil) return { estado: 'error', perfil: null } as const
  return { estado: 'dentro', perfil: lectura.perfil } as const
}
