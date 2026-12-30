import { useEffect, useState } from 'react'
import './App.css'
const TEMAS = ['Morado', 'Verde', 'Rojo', 'Azul', 'ambar', 'Negro']
export default function App() {
  const [tema, setTema] = useState('morado')
  useEffect(() => {
    document.documentElement.dataset.tema = tema
  }, [tema])
  return (
    <main className="prueba">
      <p className="logo">Scavengers</p>
      <h1>Todo listo para empezar</h1>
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
