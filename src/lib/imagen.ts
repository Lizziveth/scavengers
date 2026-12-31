import { supabase } from './supabase.ts'
const CAJON = 'imagenes'
const LADO = 1600
const LIMITE = 1024 * 1024
/** Reduce la imagen y la convierte. Prueba con menos calidad si sigue pesando mucho */
export async function preparar(archivo: File): Promise<Blob> {
  const foto = await createImageBitmap(archivo)
  const escala = Math.min(1, LADO / Math.max(foto.width, foto.height))
  const lienzo = document.createElement('canvas')
  lienzo.width = Math.round(foto.width * escala)
  lienzo.height = Math.round(foto.height * escala)
  lienzo.getContext('2d')?.drawImage(foto, 0, 0, lienzo.width, lienzo.height)
  for (const formato of ['image/webp', 'image/jpeg']) {
    for (const calidad of [0.85, 0.7, 0.5]) {
      const lista = await new Promise<Blob | null>((listo) =>
        lienzo.toBlob(listo, formato, calidad),
      )
      if (lista?.type === formato && lista.size <= LIMITE) return lista
    }
  }
  throw new Error('grande')
}
/** Sube una imagen y devuelve su dirección */
export async function subirImagen(archivo: File) {
  const { data } = await supabase.auth.getSession()
  const lista = await preparar(archivo)
  const final = lista.type === 'image/webp' ? 'webp' : 'jpg'
  const ruta = `${data.session?.user.id}/${crypto.randomUUID()}.${final}`
  const almacen = supabase.storage.from(CAJON)
  const { error } = await almacen.upload(ruta, lista, {
    contentType: lista.type,
    cacheControl: '31536000',
  })
  if (error) throw error
  return almacen.getPublicUrl(ruta).data.publicUrl
}
/** Borra la imagen que ya no se usa. Si no es del almacén, no hace nada */
export async function borrarImagen(direccion: string | null) {
  const ruta = direccion?.split(`/${CAJON}/`)[1]
  if (ruta && direccion?.startsWith('http')) {
    await supabase.storage.from(CAJON).remove([ruta])
  }
}
