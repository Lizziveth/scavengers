/** Lo que Vite deja leer en import.meta.env */
interface ImportMetaEnv {
  readonly VITE_SUPABASE_URL: string
  readonly VITE_SUPABASE_CLAVE: string
}
interface ImportMeta {
  readonly env: ImportMetaEnv
}
