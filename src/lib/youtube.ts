import useSWR from 'swr'
const CASAS = ['youtube.com', 'm.youtube.com', 'music.youtube.com', 'youtu.be']
const enlaceDe = (texto: string) => /https?:\/\/\S+/.exec(texto)?.[0]
/** youtube.com/watch?v=…, youtu.be/…, /shorts/… y /live/… Sin vídeo, null */
function videoDe(enlace: string) {
  if (!URL.canParse(enlace)) return null
  const url = new URL(enlace)
  const casa = url.hostname.replace(/^www\./, '')
  if (!CASAS.includes(casa)) return null
  const [primero, segundo] = url.pathname.split('/').filter(Boolean)
  const suyo = casa === 'youtu.be' ? primero : (url.searchParams.get('v') ?? segundo)
  return suyo && /^[\w-]{11}$/.test(suyo) ? suyo : null
}
/** Lo que se escribe en Soundtrack: un nombre, un enlace o las dos cosas */
export function leerCancion(texto: string) {
  const enlace = enlaceDe(texto)
  if (!enlace) return { nombre: texto, enlace: null, video: null }
  const nombre = texto.replace(enlace, '').replace(/^[\s:,–-]+|[\s:,–-]+$/g, '')
  return { nombre, enlace, video: videoDe(enlace) }
}
/** Cómo se llama el vídeo. Si YouTube no contesta, undefined */
export function useTitulo(video: string | null) {
  const { data } = useSWR(
    video && `youtube-${video}`,
    async () => {
      const url = encodeURIComponent(`https://www.youtube.com/watch?v=${video}`)
      const r = await fetch(`https://www.youtube.com/oembed?format=json&url=${url}`)
      if (!r.ok) throw new Error(`YouTube: ${r.status}`)
      const { title } = (await r.json()) as { title: string }
      return title
    },
    { revalidateOnFocus: false, shouldRetryOnError: false },
  )
  return data
}
