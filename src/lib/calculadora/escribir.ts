import type { Nodo } from '../formulas/piezas.ts'
import { numero } from '../numeros.ts'
const SIGNO = { '+': '+', '-': '−', '*': '×', '/': '/' }
/** Los que van dentro de un × o un / necesitan paréntesis si suman o restan */
const suelta = (n: Nodo) => n.t === 'op' && (n.o === '+' || n.o === '-')
export function escribir(n: Nodo, datos: Record<string, number>, porDado = 1): string {
  const dentro = (x: Nodo, veces: boolean): string => {
    const dado = x.t === 'dado' || (x.t === 'var' && x.n === 'dados')
    if (dado && !veces && porDado !== 1) {
      const clave = x.t === 'dado' ? x.clave : 'dados'
      return `${numero(datos[clave] ?? 0)} × ${numero(porDado)}`
    }
    const texto = escribir(x, datos, porDado)
    return veces && suelta(x) ? `(${texto})` : texto
  }
  switch (n.t) {
    case 'num':
      return numero(n.v, 2)
    case 'dado':
      return numero(datos[n.clave] ?? 0)
    case 'var':
      return n.n in datos ? `${numero(datos[n.n], 2)} ${n.n}` : n.n
    case 'menos':
      return `−${dentro(n.a, true)}`
    case 'fn':
      return `${n.n}(${n.args.map((x) => escribir(x, datos, porDado)).join('; ')})`
    case 'op': {
      if (n.o === '/' && n.b.t === 'num' && n.b.v === 100) {
        return `${dentro(n.a, true)} %`
      }
      const veces = n.o === '*' || n.o === '/'
      return `${dentro(n.a, veces)} ${SIGNO[n.o]} ${dentro(n.b, veces)}`
    }
  }
}
