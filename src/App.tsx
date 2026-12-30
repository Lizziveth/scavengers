import { useEffect, useState } from 'react'
import './app.css'
const TEMAS = ['morado', 'verde', 'rojo', 'azul', 'ambar', 'negro']
export default function App() {
  const [tema, setTema] = useState('morado')
  useEffect(() => {
    document.documentElement.dataset.tema = tema
  }, [tema])
  return (
    <main className="prueba">
      <p className="logo">Scavengers</p>
      <h1>Hojas de pj, reglas, historia</h1>
      <div className="temas">
        {TEMAS.map((t) => (
          <button
            key={t}
            type="button"
            className="boton"
            aria-pressed={t === tema}
            onClick={() => setTema(t)}
          >
            {t === 'ambar' ? 'Ámbar' : t}
          </button>
        ))}
      </div>
    </main>
  )
}
