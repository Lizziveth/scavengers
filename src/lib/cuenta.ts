import { aCorreo } from './correo.ts'
import { supabase } from './supabase.ts'
export function entrarConDiscord() {
  return supabase.auth.signInWithOAuth({
    provider: 'discord',
    options: { redirectTo: window.location.href },
  })
}
export function entrarConUsuario(usuario: string, contrasena: string) {
  return supabase.auth.signInWithPassword({
    email: aCorreo(usuario),
    password: contrasena,
  })
}
export function salir() {
  return supabase.auth.signOut({ scope: 'local' })
}
