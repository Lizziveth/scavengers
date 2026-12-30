/** esta cosa añade automáticamene @scavengers.local al usuario para que ingrese por supabase */

export const DOMINIO = 'scavengers.local'
export function aCorreo(usuario: string) {
  const limpio = usuario.trim().toLowerCase()
  if (limpio.includes('@')) return limpio
  const sinTildes = limpio.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
  return `${sinTildes.replace(/\s+/g, '.')}@${DOMINIO}`
}
