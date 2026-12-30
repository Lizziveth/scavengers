import { DE_LA_HOJA, FUNCIONES, type Nodo, type Valores } from './piezas.ts'
/** Lo que hay que preguntar antes de tirar, ya sea un dado, u informacion (peso de la cadena por ej) */
export function datosQuePide(n: Nodo, vistos = new Set<string>()): string[] {
  if (n.t === 'dado') vistos.add(n.clave)
  if (n.t === 'var' && !DE_LA_HOJA.includes(n.n)) vistos.add(n.n)
  if (n.t === 'menos') datosQuePide(n.a, vistos)
  if (n.t === 'fn') n.args.forEach((x) => datosQuePide(x, vistos))
  if (n.t === 'op') {
    datosQuePide(n.a, vistos)
    datosQuePide(n.b, vistos)
  }
  return [...vistos]
}
function valor(clave: string, v: Valores) {
  if (v[clave] === undefined) throw new Error(`Falta el valor de “${clave}”`)
  return v[clave]
}
/** porDado, cuánto vale cada punto de un dado, 1 10 100 1000 etc */
export function calcular(n: Nodo, v: Valores, porDado = 1): number {
  switch (n.t) {
    case 'num':
      return n.v
    case 'dado':
      return valor(n.clave, v) * porDado
    case 'var':
      return valor(n.n, v) * (n.n === 'dados' ? porDado : 1)
    case 'menos':
      return -calcular(n.a, v, porDado)
    case 'fn':
      return FUNCIONES[n.n](...n.args.map((x) => calcular(x, v, porDado)))
    case 'op': {
      // Un dado que multiplica cuenta tal cual
      const veces = n.o === '*' || n.o === '/'
      const lado = (x: Nodo) => calcular(x, v, veces && x.t === 'dado' ? 1 : porDado)
      const a = lado(n.a)
      const b = lado(n.b)
      if (n.o === '/' && b === 0) throw new Error('No se puede dividir entre 0')
      return n.o === '+' ? a + b : n.o === '-' ? a - b : n.o === '*' ? a * b : a / b
    }
  }
}
