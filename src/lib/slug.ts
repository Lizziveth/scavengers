/** Ángel de Obsidiana → angel-de-obsidiana */
export function aSlug(nombre: string) {
  const limpio = nombre
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
  return limpio || 'sin-nombre'
}
type Respuesta<T> = { data: T; error: { code?: string } | null }
/** Prueba angel, angel-2, angel-3… hasta dar con una dirección libre */
export async function conSlugLibre<T>(
  nombre: string,
  crea: (slug: string) => PromiseLike<Respuesta<T>>,
) {
  const base = aSlug(nombre)
  let r = await crea(base)
  for (let n = 2; r.error?.code === '23505' && n < 50; n++)
    r = await crea(`${base}-${n}`)
  return r
}
