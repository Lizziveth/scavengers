import useSWR from 'swr'
import { supabase } from '../supabase.ts'
import type { Hoja } from './tipos.ts'
/** Las diez cosas que se pueden apuntar. Las relaciones son cinco en una */
export type Clase = 'capitulo' | 'hecho' | 'objetivo' | 'combate' | 'lugar' | Relacion
export type Relacion = 'aliado' | 'pareja' | 'familia' | 'enemigo' | 'sello'
export type TextoDeHoja = {
  id: number
  tipo: 'capitulo' | 'hecho' | 'objetivo' | 'combate' | 'relacion' | 'lugar' | 'nota'
  titulo: string
  contenido: string
  orden: number
  privada: boolean
  datos: {
    /** De un capítulo: los objetos que salen en él, por su nombre */
    objetos?: string[]
    /** De un objetivo */
    clase?: string
    estado?: Estado | ''
    /** De un hecho: lo que se cuenta aparte. Puede no estar */
    descripcion?: string
    /** De una relación */
    que?: Relacion
  }
}
export type Estado = 'curso' | 'cumplido' | 'fallido'
export const ESTADOS: Record<Estado, [uno: string, varios: string]> = {
  curso: ['En curso', 'En curso'],
  cumplido: ['Cumplido', 'Cumplidos'],
  fallido: ['Fallido', 'Fallidos'],
}
export function useTextos(personaje: number) {
  return useSWR(['textos', personaje], async () => {
    const { data, error } = await supabase
      .from('personaje_textos')
      .select('id, tipo, titulo, contenido, orden, privada, datos')
      .eq('personaje_id', personaje)
      .neq('tipo', 'companero')
      .order('orden')
      .order('id')
      .returns<TextoDeHoja[]>()
    if (error) throw error
    return data
  })
}
const RELACIONES = ['aliado', 'pareja', 'familia', 'enemigo', 'sello']
/** Los de una clase. Un aliado es una relación cuyo dato que es aliado */
export function deClase(textos: TextoDeHoja[], clase: Clase | 'nota') {
  return RELACIONES.includes(clase)
    ? textos.filter((t) => t.tipo === 'relacion' && t.datos.que === clase)
    : textos.filter((t) => t.tipo === clase)
}
/** Con qué se guarda cada clase: el tipo de la fila y sus datos */
export function comoSeGuarda(clase: Clase | 'nota', datos: TextoDeHoja['datos'] = {}) {
  return RELACIONES.includes(clase)
    ? { tipo: 'relacion', datos: { ...datos, que: clase as Relacion } }
    : { tipo: clase, datos }
}
/** Uno sin estado todavía cuenta como en curso */
export const estaEn = (t: TextoDeHoja, estado: Estado) =>
  (t.datos.estado || 'curso') === estado
type ConNombre = Pick<Hoja, 'identidad' | 'nombre'>
/** Ella y 4 más. Si no se sabe cómo llamarle, con su nombre */
export function yCuantosMas({ identidad, nombre }: ConNombre, cuantos: number) {
  const genero = (identidad.genero ?? '').toLowerCase()
  let quien = nombre.split(' ')[0]
  if (/^(mujer|femenin)/.test(genero)) quien = 'Ella'
  if (/^(hombre|masculin)/.test(genero)) quien = 'Él'
  return `${quien} y ${cuantos} más`
}
