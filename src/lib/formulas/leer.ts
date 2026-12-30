import { FUNCIONES, nombreDeDato, sinTildes, type Nodo } from './piezas.ts'
import { trocear } from './trocear.ts'
/** Lee una fórmula sin ejecutarla como código*/
export function leer(texto: string): Nodo {
  const p = trocear(texto)
  let i = 0
  if (!p.length) throw new Error('La fórmula está vacía')
  const pide = (x: string) => {
    if (p[i++] !== x) throw new Error(`Falta “${x}”`)
  }
  const cadena = (signos: string, siguiente: () => Nodo) => {
    let a = siguiente()
    while (p[i] && signos.includes(p[i])) {
      const o = p[i++] as '+' | '-' | '*' | '/'
      a = { t: 'op', o, a, b: siguiente() }
    }
    return a
  }
  const suma = (): Nodo => cadena('+-', mult)
  const mult = (): Nodo => cadena('*/', signo)
  const signo = (): Nodo => {
    if (p[i] === '-') return (i++, { t: 'menos', a: signo() })
    let a = pieza()
    while (p[i] === '%') {
      i++
      a = { t: 'op', o: '/', a, b: { t: 'num', v: 100 } }
    }
    return a
  }
  const pieza = (): Nodo => {
    const x = p[i++]
    if (x === undefined) throw new Error('La fórmula está sin terminar')
    if (x === '(') {
      const a = suma()
      pide(')')
      return a
    }
    if (/^\d+[dD]\d+$/.test(x)) return { t: 'dado', clave: x.toUpperCase() }
    if (/^\d/.test(x)) {
      return { t: 'num', v: Number(x.replaceAll('.', '').replace(',', '.')) }
    }
    if (!/^\p{L}/u.test(x)) throw new Error(`No esperaba “${x}”`)
    return p[i] === '(' ? funcion(x) : { t: 'var', n: nombreDeDato(x) }
  }
  const funcion = (x: string): Nodo => {
    const n = sinTildes(x)
    if (!FUNCIONES[n]) throw new Error(`No existe la función “${x}”`)
    i++
    const args = [suma()]
    while (p[i] === ';') {
      i++
      args.push(suma())
    }
    pide(')')
    return { t: 'fn', n, args }
  }
  const arbol = suma()
  if (i < p.length) throw new Error(`Sobra “${p[i]}”`)
  return arbol
}
