export type Trozo =
  | { t: 'texto'; v: string }
  | { t: 'fuerte'; v: string }
  /** nombre: a qué lleva. v: lo que se lee */
  | { t: 'clave'; nombre: string; v: string }
/** [[Enfermo]], [[Second Job|primera evolución]] y **importante** */
export function trocear(texto: string): Trozo[] {
  const trozos: Trozo[] = []
  let desde = 0
  for (const m of texto.matchAll(/\[\[([^\]|]+)(?:\|([^\]]+))?\]\]|\*\*([^*]+)\*\*/g)) {
    if (m.index > desde) trozos.push({ t: 'texto', v: texto.slice(desde, m.index) })
    const [todo, nombre, visto, fuerte] = m
    trozos.push(
      fuerte ? { t: 'fuerte', v: fuerte } : { t: 'clave', nombre, v: visto ?? nombre },
    )
    desde = m.index + todo.length
  }
  if (desde < texto.length) trozos.push({ t: 'texto', v: texto.slice(desde) })
  return trozos
}
const LISTA = new Intl.ListFormat('es')
/** ['Uno', 'Dos', 'Tres'] → Uno, Dos y Tres */
export const enLista = (cosas: string[]) => LISTA.format(cosas)

/** Una línea vacía separa los párrafos */
export const parrafos = (texto: string) =>
  texto
    .split(/\n\s*\n/)
    .map((p) => p.trim())
    .filter(Boolean)
/** El mismo texto sin las marcas, para un resumen o una vista previa */
export const sinMarcas = (texto: string) =>
  trocear(texto)
    .map((x) => x.v)
    .join('')
