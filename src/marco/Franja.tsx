import { useSyncExternalStore } from 'react'
import { useQuien } from '../lib/quien.ts'
import '../piezas/Avisos.css'
function vigila(cambio: () => void) {
  window.addEventListener('online', cambio)
  window.addEventListener('offline', cambio)
  return () => {
    window.removeEventListener('online', cambio)
    window.removeEventListener('offline', cambio)
  }
}
export function Franja() {
  const { estado, perfil } = useQuien()
  const conRed = useSyncExternalStore(vigila, () => navigator.onLine)
  const texto = !conRed
    ? 'Estás sin conexión. Lo que cambies ahora no se guardará.'
    : estado === 'error'
      ? 'No se ha podido leer tu cuenta. Recarga la página.'
      : perfil && !perfil.activo
        ? 'Tu cuenta espera a que el GM la active. Mientras tanto puedes ir de visitante.'
        : ''
  return (
    <div className="franja" role="status">
      {texto && (
        <p className="aviso">
          <span className="signo">!</span>
          {texto}
        </p>
      )}
    </div>
  )
}
