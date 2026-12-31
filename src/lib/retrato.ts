/** retrato-mara → /imagenes/retrato-mara-72x96.webp. Una dirección no se toca */
export function direccion(imagen: string, medida: string) {
  return imagen.startsWith('retrato-') ? `/imagenes/${imagen}-${medida}.webp` : imagen
}
