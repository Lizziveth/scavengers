import { useEffect, useState } from 'react'
import Entrada from './Entrada.tsx'
import { salir } from './lib/cuenta.ts'
import { useSesion } from './lib/sesion.ts'
import { supabase } from './lib/supabase.ts'
import { TEMAS, type Perfil, type Tema } from './lib/tipos.ts'
import './app.css'
export default function App() {
  const { estado, perfil } = useSesion()
  const [elegido, setElegido] = useState<Tema | null>(null)
  // el tema que acabas de elegir, el de la cuenta o el default
  const tema = elegido ?? perfil?.tema ?? 'morado'
  useEffect(() => {
    document.documentElement.dataset.tema = tema
  }, [tema])
  async function elegirTema(nuevo: Tema) {
    setElegido(nuevo)
    if (perfil)
      await supabase.from('perfiles').update({ tema: nuevo }).eq('id', perfil.id)
  }
  return (
    <main className="prueba">
      <p className="logo">Scavengers</p>
      <h1>{perfil ? `Hola, ${perfil.nombre}` : 'Entrar'}</h1>
      {estado === 'cargando' && <p role="status">Comprobando tu cuenta…</p>}
      {estado === 'error' && <p role="alert">No se pudo leer tu cuenta. Recarga.</p>}
      {estado === 'fuera' && <Entrada />}
      {perfil && (
        <>
          <p role="status">{mensajeDeCuenta(perfil)}</p>
          <button type="button" className="boton" onClick={() => salir()}>
            Cerrar sesión
          </button>
        </>
      )}
      <div className="temas">
        {TEMAS.map((t) => (
          <button
            key={t}
            type="button"
            className="boton"
            aria-pressed={t === tema}
            onClick={() => elegirTema(t)}
          >
            {t === 'ambar' ? 'ámbar' : t}
          </button>
        ))}
      </div>
    </main>
  )
}
function mensajeDeCuenta(perfil: Perfil) {
  if (!perfil.activo) return 'no estas activo'
  if (perfil.rol === 'gm') return 'Sos gm crack'
  return 'crea y edita hojas'
}
