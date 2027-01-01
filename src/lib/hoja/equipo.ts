import { listaDeBonos } from '../mecanicas/bonos.ts'
import { conSigno } from '../numeros.ts'
import type { Hoja, Objeto } from './tipos.ts'
export const PUESTOS = [
  'Casco',
  'Capa',
  'Hombreras',
  'Pechera',
  'Cinturón',
  'Pantalón',
  'Botas',
  'Guantes',
  'Arma principal',
  'Segunda mano',
  'Accesorio 1',
  'Accesorio 2',
  'Accesorio 3',
  'Accesorio 4',
] as const
export const ARMAS = ['Arma principal', 'Segunda mano']
/** Las cartas que todavía no van en ninguna pieza */
export const SIN_COLOCAR = 'Cartas'
export const BONOS =
  'HP,SP,STR,AGI,DEX,CNS,INT,LCK,CHR,SAB,ATK,MATK,DEF,MDEF,ASPD,MOV'.split(',')
const AL_LEER =
  'STR,AGI,DEX,CNS,INT,LCK,CHR,SAB,ATK,MATK,HP,SP,DEF,MDEF,ASPD,MOV'.split(',')
/** Accesorio 1 y Accesorio 4 son la misma clase de hueco */
export const claseDePuesto = (puesto: string | null) =>
  puesto?.startsWith('Accesorio') ? 'Accesorio' : puesto
export const equipadoEn = (objetos: Objeto[], puesto: string) =>
  objetos.find((o) => o.equipado && o.puesto === puesto)
/** Cómo queda la mochila al poner algo en un hueco. Con null, se guarda */
export function alCambiar(objetos: Objeto[], cual: Objeto, hueco: string | null) {
  return objetos.map((o) => {
    if (o.id === cual.id) return { ...o, equipado: !!hueco, puesto: hueco ?? o.puesto }
    return o.equipado && o.puesto === hueco ? { ...o, equipado: false } : o
  })
}
/** Todo lo que puede ir en un puesto, esté puesto o guardado */
export const paraPuesto = (objetos: Objeto[], puesto: string) =>
  objetos.filter((o) => claseDePuesto(o.puesto) === claseDePuesto(puesto))
/** Aguja del Guardatiempo +5 */
export const nombreDe = (o: Objeto) =>
  o.mejora ? `${o.nombre} +${o.mejora}` : o.nombre
export const efectoDe = (o: Objeto) => o.efecto ?? o.objeto?.efecto ?? ''
/** ¿Ha cambiado algo respecto al objeto de la wiki? La mejora no cuenta */
export function modificado(o: Objeto) {
  if (!o.objeto) return false
  const { nombre, efecto, bonos } = o.objeto
  const texto = (b: Objeto['bonos']) => JSON.stringify(listaDeBonos(b))
  return (
    o.nombre !== nombre ||
    (o.efecto !== null && o.efecto !== (efecto ?? '')) ||
    texto(o.bonos) !== texto(bonos)
  )
}
/** Dónde va una carta, en una palabra: Casco, Aguja, Cinturón */
export function nombreCorto(o: Objeto) {
  if (o.puesto === SIN_COLOCAR) return '[pieza]'
  const suelta =
    ARMAS.includes(o.puesto ?? '') || claseDePuesto(o.puesto) === 'Accesorio'
  return suelta || o.objeto?.conjunto ? o.nombre.split(' ')[0] : (o.puesto ?? o.nombre)
}
const une = (lista: string[]) =>
  lista.length < 2
    ? lista.join('')
    : `${lista.slice(0, -1).join(', ')} y ${lista.at(-1)}`
/** +800 STR, +200.000 de Vida y −2 ASPD */
export function textoDeBonos(o: Objeto, sp = 'SP', conEfecto = true) {
  const lista = AL_LEER.flatMap((clave) => {
    const n = o.bonos[clave]
    if (!n || typeof n === 'boolean') return []
    if (typeof n === 'string') return [`${n} de ${clave}`]
    if (clave === 'HP') return [`${conSigno(n)} de Vida`]
    return [`${conSigno(n)} ${clave === 'SP' ? `de ${sp}` : clave}`]
  })
  const partes = [une(lista), conEfecto && lista.length < 2 ? efectoDe(o) : '']
  return partes.filter(Boolean).join('. ') || 'Sin bonos'
}
/** Todas las cartas de la hoja, con la pieza y la ranura en la que están */
export function cartasDe(hoja: Pick<Hoja, 'objetos'>) {
  const orden = (o: Objeto) => (o.puesto === SIN_COLOCAR ? 1 : 0)
  return hoja.objetos
    .filter((o) => o.equipado || o.puesto === SIN_COLOCAR)
    .sort((a, b) => orden(a) - orden(b))
    .flatMap((objeto) =>
      objeto.cartas.flatMap((carta, ranura) =>
        carta ? [{ carta, objeto, ranura }] : [],
      ),
    )
}
export const ranuras = (objetos: Objeto[]) =>
  objetos.reduce((n, o) => n + (o.equipado ? o.cartas.length : 0), 0)
