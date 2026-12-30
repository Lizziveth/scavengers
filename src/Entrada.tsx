import { useState } from 'react'
import { entrarConDiscord, entrarConUsuario } from './lib/cuenta.ts'
export default function Entrada() {
  const [aviso, setAviso] = useState('')
  async function entrar(datos: FormData) {
    const usuario = String(datos.get('usuario'))
    const { error } = await entrarConUsuario(usuario, String(datos.get('contrasena')))
    setAviso(error ? 'El usuario o la contraseña no coinciden.' : '')
  }
  return (
    <>
      <button
        type="button"
        className="boton principal"
        onClick={() => entrarConDiscord()}
      >
        Entrar con Discord
      </button>
      <form action={entrar} className="entrada">
        <label>
          Usuario
          <input name="usuario" autoComplete="username" required />
        </label>
        <label>
          Contraseña
          <input
            name="contrasena"
            type="password"
            autoComplete="current-password"
            required
          />
        </label>
        <button type="submit" className="boton">
          Entrar
        </button>
        {aviso && <p role="alert">{aviso}</p>}
      </form>
    </>
  )
}
