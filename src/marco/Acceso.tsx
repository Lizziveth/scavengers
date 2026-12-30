import { useActionState } from 'react'
import { entrarConDiscord, entrarConUsuario } from '../lib/cuenta.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Ventana } from '../piezas/Ventana.tsx'
const NO_COINCIDEN = 'El usuario y la contraseña no coinciden. Revísalos.'
const SIN_RED = 'No hay conexión. Vuelve a intentarlo.'
export function Acceso({ cierra }: { cierra: () => void }) {
  const [fallo, entrar, entrando] = useActionState(
    async (_antes: { usuario: string; error: string }, datos: FormData) => {
      const usuario = String(datos.get('usuario'))
      const { error } = await entrarConUsuario(usuario, String(datos.get('contrasena')))
      if (!error) cierra()
      const sinRed = error?.name === 'AuthRetryableFetchError'
      return { usuario, error: error ? (sinRed ? SIN_RED : NO_COINCIDEN) : '' }
    },
    { usuario: '', error: '' },
  )
  return (
    <Ventana titulo="Acceso" cierra={cierra} ancho={416} className="acceso">
      <Boton ancho onClick={() => entrarConDiscord()}>
        Entrar con Discord
      </Boton>
      <form action={entrar}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Usuario"
            name="usuario"
            defaultValue={fallo.usuario}
            placeholder="usuario"
            autoComplete="username"
            required
          />
          <CampoTexto
            etiqueta="Contraseña"
            name="contrasena"
            type="password"
            placeholder="Tu contraseña"
            autoComplete="current-password"
            error={fallo.error}
            required
          />
          <Boton type="submit" tipo="primario" ancho cargando={entrando && 'Entrando…'}>
            Entrar
          </Boton>
          <p className="t-dato suave">¿No tienes cuenta? Pídesela a tu GM.</p>
        </Columna>
      </form>
    </Ventana>
  )
}
