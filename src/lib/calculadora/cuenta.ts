import { calcular } from '../formulas/calcular.ts'
import { esDado, probar } from '../formulas/probar.ts'
import { numero } from '../numeros.ts'
import type { Nodo } from '../formulas/piezas.ts'
import { cuanto, tieneDados, type Activo, type Combate } from './combate.ts'
import { escribir } from './escribir.ts'
import { afecta, type EnSuSitio } from './etiquetas.ts'
import type { Paso } from './tipos.ts'
export type PasoDeCuenta = {
  titulo: string
  /** De dónde sale: Fuerza energética, Reacción natural */
  detalle: string
  /** +60 % o +1.135 */
  cambio: { n: number; unidad?: '%' | '×' } | null
  /** Cómo queda después de este paso */
  queda: number
}
export type Cuenta = {
  arbol: Nodo
  /** Los dados y datos que pide */
  pide: string[]
  datos: Record<string, number>
  pasos: PasoDeCuenta[]
  /** null: esa habilidad no sale así */
  normal: number | null
  critico: number | null
  aparte: { texto: string; n: number; por: string }[]
  /** Los dados de los modificadores encendidos: el 1D6 de Aim */
  deMods: { clave: string; dado: string }[]
}
export type Fallida = { error: string }
/** Lo que vale un dato si nadie lo ha escrito: el mínimo del dado, 0 dados o 1 */
export function porDefecto(dato: string) {
  if (dato === 'dados') return 0
  return esDado(dato) ? parseInt(dato) : 1
}
const nombres = (lista: { nombre: string }[]) =>
  [...new Set(lista.map((x) => x.nombre))].sort().join(', ') || 'Nada encendido'
/** El 1D6 de Aim no es el 1D6 de la habilidad: cada uno se tira por su cuenta */
function deDados(activo: Activo) {
  const prueba = probar(String(activo.efecto.cantidad))
  if (!prueba.bien) throw new Error(prueba.error)
  const suyos = prueba.pide.map((dado) => ({
    dado,
    clave: `${dado} de ${activo.nombre}`,
  }))
  return { activo, arbol: prueba.arbol, suyos }
}
export function contar(
  x: EnSuSitio,
  c: Combate,
  escritos: Record<string, number> = {},
  /** Por el elemento del enemigo: 2, 1 o 0,5 */
  porElemento = 1,
): Cuenta | Fallida {
  const h = x.habilidad
  const prueba = probar(h.formula ?? '')
  if (!prueba.bien) return { error: prueba.error }
  const { arbol, pide } = prueba
  const datos = Object.fromEntries(pide.map((d) => [d, escritos[d] ?? porDefecto(d)]))
  const todos = c.activos.filter((a) => afecta(a.efecto.ambito, x))
  // Los dados se suman al final, cuando ya han contado todos los modificadores
  const conDados = todos.filter((a) => tieneDados(a.efecto.cantidad)).map(deDados)
  const deMods = conDados.flatMap((a) => a.suyos)
  for (const { clave, dado } of deMods)
    datos[clave] = escritos[clave] ?? porDefecto(dado)
  const suyos = todos.filter((a) => !tieneDados(a.efecto.cantidad))
  const de = (que: string, paso?: Paso) =>
    suyos.filter(
      ({ efecto: e }) => e.que === que && (!paso || (e.paso ?? 'terceros') === paso),
    )
  const suma = (lista: typeof suyos) =>
    lista.reduce((n, a) => n + cuanto(a.efecto.cantidad, c.valores) * a.veces, 0)
  let queda: number
  try {
    queda = calcular(arbol, { ...c.valores, ...datos }, c.porDado)
  } catch (error) {
    return { error: error instanceof Error ? error.message : 'No se puede calcular' }
  }
  const pasos: PasoDeCuenta[] = [{ titulo: 'Base', detalle: '', cambio: null, queda }]
  const cuenta = { arbol, pide, datos, pasos, aparte: [], deMods }
  // Una cura no pasa por los bonos de daño
  if (h.tipo === 'cura') return { ...cuenta, deMods: [], normal: queda, critico: null }
  const anade = (titulo: string, lista: typeof suyos, unidad?: '%') => {
    const n = suma(lista)
    queda = unidad ? queda * (1 + n / 100) : queda + n
    pasos.push({ titulo, detalle: nombres(lista), cambio: { n, unidad }, queda })
  }
  const aLaBase = de('base')
  if (aLaBase.length) anade('Suma a la base', aLaBase)
  anade('Terceros', de('dano', 'terceros'), '%')
  anade('Clase y raza', de('dano', 'clase'), '%')
  const planos = de('suma')
  if (planos.length) anade('Se suma', planos)
  anade('Fits', de('dano', 'fits'), '%')
  const antes = queda
  const finales = de('dano', 'final')
  if (finales.length) anade('Cartas y finales', finales, '%')
  const final = suma(finales) / 100
  // Un crítico suma al último paso. Si solo sale con crítico, ya cuenta como normal
  const extra = h.soloCritico ? c.danoCritico - 2 : c.danoCritico - 1
  const critico = h.critico || h.soloCritico ? antes * (1 + final + extra) : null
  let alFinal = 0
  const fuera = de('aparte').map((a) => ({
    texto: a.efecto.nombre ?? 'de daño aparte',
    n: cuanto(a.efecto.cantidad, c.valores) * a.veces,
    por: a.nombre,
  }))
  for (const { activo: a, arbol: suyo, suyos: dados } of conDados) {
    const salen = Object.fromEntries(dados.map((d) => [d.dado, datos[d.clave]]))
    const n = calcular(suyo, { ...c.valores, ...salen }, c.porDado) * a.veces
    if (a.efecto.que === 'aparte') {
      fuera.push({ texto: a.efecto.nombre ?? 'de daño aparte', n, por: a.nombre })
    } else if (a.efecto.que === 'suma') {
      alFinal += n
      queda += n
      const solo = suyo.t === 'dado' && c.porDado !== 1
      const texto = solo
        ? `${numero(salen[suyo.clave])} × ${numero(c.porDado)}`
        : escribir(suyo, salen, c.porDado)
      const que = a.efecto.cuando === 'ronda' ? ' rondas' : ''
      pasos.push({
        titulo: a.nombre,
        detalle:
          a.veces > 1
            ? `${suyo.t === 'op' ? `(${texto})` : texto} × ${numero(a.veces)}${que}`
            : texto,
        cambio: { n },
        queda,
      })
    }
  }
  // Lo último de todo: el enemigo recibe el doble o la mitad del golpe entero
  if (porElemento !== 1) {
    queda *= porElemento
    pasos.push({
      titulo: 'Elemento',
      detalle: porElemento > 1 ? 'Ventaja' : 'Desventaja',
      cambio: { n: porElemento, unidad: '×' },
      queda,
    })
  }
  return {
    ...cuenta,
    normal: h.soloCritico ? null : queda,
    critico: critico === null ? null : (critico + alFinal) * porElemento,
    aparte: fuera,
  }
}
