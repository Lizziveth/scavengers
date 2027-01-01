import { sinTildes } from './formulas/piezas.ts'
import { probar } from './formulas/probar.ts'
import type { HabilidadDeWiki, OrigenEntero } from './mecanicas/tipos.ts'
import { TIPOS, type TipoDeHabilidad } from './tipos.ts'
const CELDA = /(?:"((?:[^"]|"")*)"(?=[\t\n]|$)|([^\t\n]*))(\t|\n|$)/g
/** Las filas y celdas de lo copiado en Excel */
export function celdas(pegado: string) {
  const filas: string[][] = [[]]
  for (const [, entera, suelta, corte] of pegado.replaceAll('\r', '').matchAll(CELDA)) {
    filas.at(-1)!.push((entera?.replaceAll('""', '"') ?? suelta).trim())
    if (corte === '\n') filas.push([])
  }
  return filas.filter((fila) => fila.some(Boolean))
}
export type Pegada = {
  clase: string
  nombre: string
  tipo: TipoDeHabilidad
  efecto: string
  coste: string | null
  formula: string | null
}
export type Leido = {
  bien: Pegada[]
  /** Clases que no existen y se crearán */
  clases: string[]
  /** Lo que no se carga, y por qué */
  mal: string[]
  /** Se cargan, pero sin fórmula */
  avisos: string[]
}
/** Columnas: clase, nombre, tipo, qué hace, coste y fórmula */
export function leePegado(
  pegado: string,
  origenes: OrigenEntero[],
  habilidades: HabilidadDeWiki[],
): Leido {
  const leido: Leido = { bien: [], clases: [], mal: [], avisos: [] }
  const idDe = new Map(origenes.map((o) => [sinTildes(o.nombre), o.id]))
  const tipos = new Map(
    Object.entries(TIPOS).map(([tipo, t]) => [sinTildes(t), tipo as TipoDeHabilidad]),
  )
  const ya = new Set(habilidades.map((h) => `${h.origen_id} ${sinTildes(h.nombre)}`))
  const nuevas = new Map<string, string>()
  for (const [n, fila] of celdas(pegado).entries()) {
    const [clase = '', nombre = '', suTipo = '', efecto = '', coste = ''] = fila
    const formula = fila[5] ?? ''
    if (!n && sinTildes(clase) === 'clase') continue
    const quien = `Fila ${n + 1}${nombre && `, ${nombre}`}`
    const tipo = tipos.get(sinTildes(suTipo))
    const clave = sinTildes(clase)
    const suya = `${idDe.get(clave) ?? clave} ${sinTildes(nombre)}`
    if (!clase || !nombre) {
      leido.mal.push(`${quien}: falta ${clase ? 'el nombre' : 'la clase'}.`)
    } else if (!tipo) {
      leido.mal.push(`${quien}: el tipo “${suTipo}” no existe.`)
    } else if (ya.has(suya)) {
      leido.mal.push(`${quien}: ${clase} ya la tiene.`)
    } else {
      ya.add(suya)
      if (!idDe.has(clave) && !nuevas.has(clave)) nuevas.set(clave, clase)
      const vale = !formula || probar(formula).bien
      if (!vale) leido.avisos.push(`${quien}: no se entiende la fórmula ${formula}.`)
      leido.bien.push({
        clase,
        nombre,
        tipo,
        // Una fórmula que no se entiende se guarda escrita, para no perderla
        efecto: vale ? efecto : `${efecto} (Fórmula: ${formula})`.trim(),
        coste: coste || null,
        formula: (vale && formula) || null,
      })
    }
  }
  return { ...leido, clases: [...nuevas.values()] }
}
/** Como la guarda la base de datos */
export function aFila(h: Pegada, origen_id: number) {
  const { nombre, tipo, efecto, coste, formula } = h
  const sin = tipo === 'dano' || tipo === 'cura' ? 'pendiente' : 'no_lleva'
  const formula_estado = formula ? 'lista' : sin
  return { origen_id, nombre, tipo, efecto, coste, formula, formula_estado }
}
