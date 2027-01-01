import { useState } from 'react'
import { leerCancion, useTitulo } from '../lib/youtube.ts'
import './Cancion.css'
/** El soundtrack: un nombre tal cual, o el vídeo de YouTube para escucharlo ahí mismo */
export function Cancion({ texto }: { texto: string }) {
  const { nombre, enlace, video } = leerCancion(texto)
  const titulo = useTitulo(nombre ? null : video)
  const [suena, setSuena] = useState(false)
  if (!enlace) return texto
  const seLlama = nombre || titulo || (video ? 'Vídeo de YouTube' : enlace)
  const abre = (
    <a className="accion" href={enlace} target="_blank" rel="noreferrer">
      {seLlama}
    </a>
  )
  if (!video) return <div className="cancion">{abre}</div>
  return (
    <div className="cancion">
      {suena ? (
        <iframe
          src={`https://www.youtube-nocookie.com/embed/${video}?autoplay=1`}
          title={seLlama}
          allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
          referrerPolicy="strict-origin-when-cross-origin"
        />
      ) : (
        <button
          type="button"
          aria-label={`Reproducir ${seLlama}`}
          onClick={() => setSuena(true)}
        >
          <img
            src={`https://i.ytimg.com/vi/${video}/hqdefault.jpg`}
            alt=""
            loading="lazy"
          />
          <svg viewBox="0 0 56 56" aria-hidden="true">
            <path className="rombo-de-cancion" d="M28 1L55 28L28 55L1 28Z" />
            <path d="M23 18L39 28L23 38Z" />
          </svg>
        </button>
      )}
      {abre}
    </div>
  )
}
