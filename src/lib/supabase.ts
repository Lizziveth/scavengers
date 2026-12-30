import { createClient } from '@supabase/supabase-js'
const url = import.meta.env.VITE_SUPABASE_URL
const clave = import.meta.env.VITE_SUPABASE_CLAVE
if (!url || !clave) {
  throw new Error('Faltan los datos de Supabase. Revisa .env.local y reinicia.')
}
export const supabase = createClient(url, clave)
