/** Lee y tira dados, con la misma forma de escribirlos que Rollem:
 * 1d20+5, 4d6k3, 2d10!, 6#4d6k3, 3d6 >> 4, 1d20 > 15
 *
 * Las reglas y el aspecto de la respuesta salen de Rollem, de David Sharer
 * (https://github.com/rollem-discord/rollem-discord), con licencia MIT. Ver LICENCIA.md */

/** Un resultado a medias. `texto` muestra de dónde sale */
type Parte = {
  valor: number
  valores: number[]
  texto: string
  pasos: number
  dados: number
}
type Tirada = Omit<Parte, 'valor'> & { valor: number | boolean; nota: string }
/** Saca un número del 1 al que le digan */
export type Azar = (caras: number) => number

/** Lo que está bien escrito pero no se puede tirar. Se le explica a quien tira */
class NoSePuede extends Error {}

/** Al azar de verdad. Repite si cae en la cola, para que todas las caras salgan igual */
const alAzar: Azar = (caras) => {
  const tope = 2 ** 32 - (2 ** 32 % caras)
  let n: number
  do n = crypto.getRandomValues(new Uint32Array(1))[0]
  while (n >= tope)
  return (n % caras) + 1
}

const deMayorAMenor = (valores: number[]) => valores.toSorted((a, b) => b - a)

/** [cuántos]d[caras][!desde][k|kh|kl|d|dh|dl|c cuántos][ns] */
const DADO = /(\d+)?d(\d+)(!(\d+)?)?(?:(kh|kl|dh|dl|k|d|c)(\d+))?(ns)?/iy
const FATE = /(\d+)?df/iy
const ENTERO = /-?\d+/y

export class Lector {
  private i = 0
  private readonly s: string
  private readonly azar: Azar
  constructor(s: string, azar: Azar) {
    this.s = s
    this.azar = azar
  }

  /** La tirada entera. Lo que va detrás, separado por un espacio, es su nota */
  lee(): Tirada | null {
    const tirada = this.comparacion()
    if (!tirada) return null
    const resto = this.s.slice(this.i)
    return !resto || /^\s/.test(resto) ? { ...tirada, nota: resto.trim() } : null
  }

  /** Si no sale, vuelve adonde estaba */
  private prueba<T>(lee: () => T | null): T | null {
    const antes = this.i
    const x = lee()
    if (x === null) this.i = antes
    return x
  }
  private casa(re: RegExp) {
    re.lastIndex = this.i
    const m = re.exec(this.s)
    if (m) this.i += m[0].length
    return m
  }
  /** Un signo, con o sin espacios alrededor */
  private signo(re: RegExp) {
    return this.casa(re)?.[1] ?? null
  }

  private comparacion(): Omit<Tirada, 'nota'> | null {
    const a = this.cuenta()
    if (!a) return null
    const con = this.prueba(() => {
      const signo = this.signo(/\s*(<=|>=|==|=|<|>)\s*/y)
      const b = signo && this.cuenta()
      if (!b) return null
      const valor = {
        '<': a.valor < b.valor,
        '<=': a.valor <= b.valor,
        '>': a.valor > b.valor,
        '>=': a.valor >= b.valor,
        '=': a.valor === b.valor,
        '==': a.valor === b.valor,
      }[signo]!
      const texto = `${a.valor} ${signo} ${b.valor} ⟵ ${a.texto} ${signo} ${b.texto}`
      return { ...junta(a, b), valor, valores: [Number(valor)], texto }
    })
    return con ?? a
  }

  /** 3d6 >> 4: cuántos dados sacan 4 o más */
  private cuenta(): Parte | null {
    const a = this.suma()
    if (!a) return null
    const con = this.prueba(() => {
      const signo = this.signo(/\s*(<<|>>)\s*/y)
      const b = signo && this.suma()
      if (!b) return null
      const n = a.valores.filter((v) =>
        signo === '>>' ? v >= b.valor : v <= b.valor,
      ).length
      const texto = `${a.texto} ${signo} ${b.texto}`
      return { ...junta(a, b), valor: n, valores: [n], texto }
    })
    return con ?? a
  }

  /** Con ++ y -- se suma o se resta a cada dado, no al total */
  private suma() {
    return this.cadena(
      /\s*(\+\+|--|\+|-)\s*/y,
      () => this.producto(),
      (a, signo, b) => {
        const n = signo[0] === '-' ? -b.valor : b.valor
        const texto = `${a.texto} ${signo} ${b.texto}`
        if (signo.length === 1) {
          const suyos = signo === '-' ? [n] : b.valores
          return { valor: a.valor + n, valores: [...a.valores, ...suyos], texto }
        }
        const valores = deMayorAMenor(a.valores.map((v) => v + n))
        const valor = a.valor + n * a.valores.length
        return { valor, valores, texto: `[${valores.join(', ')}] ⟵ ${texto}` }
      },
    )
  }

  private producto() {
    return this.cadena(
      /\s*([*/])\s*/y,
      () => this.pieza(),
      (a, signo, b) => {
        if (signo === '/' && !b.valor)
          throw new NoSePuede('No se puede dividir entre 0.')
        const por = (v: number) => (signo === '*' ? v * b.valor : v / b.valor)
        // La barra evita que Discord lo lea como cursiva
        const texto = `${a.texto} ${signo === '*' ? '\\*' : '/'} ${b.texto}`
        return { valor: por(a.valor), valores: a.valores.map(por), texto }
      },
    )
  }

  /** Una pieza y todas las que le sigan con uno de esos signos */
  private cadena(
    signos: RegExp,
    pieza: () => Parte | null,
    opera: (
      a: Parte,
      signo: string,
      b: Parte,
    ) => Pick<Parte, 'valor' | 'valores' | 'texto'>,
  ): Parte | null {
    let a = pieza()
    while (a) {
      const izquierda: Parte = a
      const sigue = this.prueba(() => {
        const signo = this.signo(signos)
        const b = signo && pieza()
        return b ? { ...junta(izquierda, b), ...opera(izquierda, signo, b) } : null
      })
      if (!sigue) break
      a = sigue
    }
    return a
  }

  private pieza(): Parte | null {
    const dentro = this.prueba(() => {
      const x = this.casa(/\(\s*/y) && this.suma()
      return x && this.casa(/\s*\)/y) ? x : null
    })
    if (dentro)
      return { ...dentro, pasos: dentro.pasos + 1, texto: `( ${dentro.texto} )` }
    const dado = this.casa(DADO)
    if (dado) return this.tira(dado)
    const fate = this.casa(FATE)
    if (fate) return this.tiraFate(Number(fate[1] ?? 1))
    const n = this.casa(ENTERO)?.[0]
    return n ? { valor: +n, valores: [+n], texto: n, pasos: 1, dados: 0 } : null
  }

  private tira([, n, c, explota, desde, quita, k, sinOrden]: RegExpExecArray): Parte {
    const cuantos = Number(n ?? 1)
    const caras = Number(c)
    if (caras < 2) throw new NoSePuede('Un dado necesita 2 caras o más.')
    if (caras > 2 ** 32) throw new NoSePuede('Ese dado tiene demasiadas caras.')
    if (cuantos > 100) throw new NoSePuede('Como mucho, 100 dados a la vez.')
    const repiteDesde = Number(desde) || caras
    if (explota && (repiteDesde < 2 || repiteDesde < caras / 1000)) {
      throw new NoSePuede(
        'Ese dado explotaría casi siempre. Sube el número de después del !',
      )
    }
    const salen: number[] = []
    for (let i = 0; i < cuantos; i++) {
      let v: number
      do salen.push((v = this.azar(caras)))
      while (explota && v >= repiteDesde)
    }
    const orden = quita?.toLowerCase()
    const cuantosK = Math.min(Number(k ?? 0), cuantos)
    const todos = salen.map((v) => ({ v, cuenta: true }))
    // De mayor a menor, desde cuál y hasta cuál cuentan
    const mayores = todos.toSorted((a, b) => a.v - b.v).reverse()
    const [de, a] = {
      k: [0, cuantosK],
      kh: [0, cuantosK],
      kl: [salen.length - cuantosK, salen.length],
      d: [0, salen.length - cuantosK],
      dl: [0, salen.length - cuantosK],
      dh: [cuantosK, salen.length],
    }[orden ?? ''] ?? [0, salen.length]
    mayores.forEach((x, i) => (x.cuenta = i >= de && i < a))
    const valores = mayores.filter((x) => x.cuenta).map((x) => x.v)
    const critico = orden === 'c' ? Number(k) : caras
    const muestra = ({ v, cuenta }: (typeof mayores)[number]) => {
      const fuerte = v >= critico || v === 1 ? `**${v}**` : `${v}`
      return cuenta ? fuerte : `~~${fuerte}~~`
    }
    const ordenVisto = { k: 'kh', d: 'dl' }[orden ?? ''] ?? orden ?? ''
    const final = `${explota ? `!${desde ?? ''}` : ''}${ordenVisto}${orden ? (orden === 'c' ? k : cuantosK) : ''}`
    return {
      valor: valores.reduce((a, b) => a + b, 0),
      valores,
      texto: `[${(sinOrden ? todos : mayores).map(muestra).join(', ')}]${cuantos}d${caras}${final}`,
      pasos: 2,
      dados: cuantos,
    }
  }

  /** Dados Fate: cada uno da -1, 0 o +1 */
  private tiraFate(cuantos: number): Parte {
    if (cuantos > 100) throw new NoSePuede('Como mucho, 100 dados a la vez.')
    const valores = deMayorAMenor(
      Array.from({ length: cuantos }, () => this.azar(3) - 2),
    )
    return {
      valor: valores.reduce((a, b) => a + b, 0),
      valores: valores.toReversed(),
      texto: `[${valores.map((v) => '-0+'[v + 1]).join(', ')}]${cuantos}dF`,
      pasos: 2,
      dados: cuantos,
    }
  }
}

const junta = (a: Parte, b: Parte) => ({
  pasos: Math.max(a.pasos, b.pasos + 1),
  dados: a.dados + b.dados,
})

/** ` 17 ` ⟵ [**12**] 1d12 + 5 */
function muestra({ valor, texto, nota }: Tirada) {
  const resultado =
    typeof valor === 'boolean'
      ? valor
        ? '**¡Éxito!**'
        : '**Fallo**'
      : `\` ${Number(valor.toFixed(2))} \``
  return `${nota && `'${nota}', `}${resultado} ⟵ ${texto.replaceAll(']', '] ')}`
}

/** Las líneas de una tirada, o ninguna si eso no es una tirada.
 * 6#1d20 la repite seis veces; s#1d20 la tapa */
function lineasDe(texto: string, pideDados: boolean, azar: Azar): string[] {
  const [, tapada, veces, tirada] = /^(s#)?(?:(\d+)#\s*)?(.*)/i.exec(texto)!
  const cuantas = Number(veces ?? 1)
  if (cuantas < 1 || cuantas > 100) return []
  try {
    const lineas: string[] = []
    for (let i = 0; i < cuantas; i++) {
      const t = new Lector(tirada, azar).lee()
      // Un número suelto no es una tirada
      if (!t || t.pasos < 2 || (pideDados && !t.dados)) return []
      lineas.push(tapada ? `||${muestra(t)}||` : muestra(t))
    }
    return lineas
  } catch (e) {
    if (e instanceof NoSePuede) return [e.message]
    throw e
  }
}

const CABE = 2000
/** Lo que se contesta a un mensaje, o nada. Si le hablan al bot, también hace cuentas sin dados */
export function responde(mensaje: string, leHablan = false, azar = alAzar) {
  const texto = mensaje.trim()
  // r1d20 y &1d20 también valen. D8 suele ser una cara, no un dado
  const conLetra = /^[r&]/.test(texto)
  const lineas = conLetra
    ? lineasDe(texto.slice(1).trim(), false, azar)
    : texto.startsWith('D') && !leHablan
      ? []
      : lineasDe(texto, !leHablan, azar)
  // Ataco con [1d20+5] y hago [2d6] de daño
  for (const [, dentro] of texto.matchAll(/\[(.+?)\]/g)) {
    lineas.push(...lineasDe(dentro.trim(), true, azar))
  }
  if (!lineas.length) return null
  const todo = lineas.join('\n')
  if (todo.length <= CABE) return todo
  // No cabe en un mensaje de Discord: solo los resultados
  const cortas = lineas.map((l) => l.split(' ⟵ ')[0] + (l.startsWith('||') ? '||' : ''))
  const corto = cortas.join('\n')
  return corto.length <= CABE ? corto : 'Son demasiados dados para un solo mensaje.'
}
