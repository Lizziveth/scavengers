import { sinTildes } from './formulas/piezas.ts'
/** ¿Está cada palabra buscada en alguno de los textos? No mira tildes ni mayúsculas */
export function coincide(buscado: string, ...textos: (string | null | undefined)[]) {
  const todo = sinTildes(textos.filter(Boolean).join(' '))
  return sinTildes(buscado)
    .split(/\s+/)
    .every((palabra) => todo.includes(palabra))
}
