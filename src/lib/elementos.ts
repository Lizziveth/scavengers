import { ELEMENTOS as DE_LA_CALCULADORA } from './calculadora/defensa.ts'
/** Los ocho que se pueden escoger al crear un personaje */
export const NATURALES = [
  'fuego',
  'tierra',
  'agua',
  'viento',
  'rayo',
  'luz',
  'oscuridad',
  'planta',
]
/** Todos, en el orden de la tabla. La clave es también el nombre de su dibujo */
const NOMBRES: Record<string, string> = {
  fuego: 'Fuego',
  agua: 'Agua',
  viento: 'Viento',
  tierra: 'Tierra',
  rayo: 'Electricidad',
  planta: 'Planta',
  luz: 'Luz',
  oscuridad: 'Oscuridad',
  veneno: 'Veneno',
  estelar: 'Estelar',
  gravedad: 'Gravedad',
  tiempo: 'Tiempo',
  neutro: 'Neutro',
  espiritual: 'Espiritual',
  psiquico: 'Psíquico',
  radiante: 'Radiante',
  necrotico: 'Necrótico',
  stasis: 'Stasis',
  wakfu: 'Wakfu',
  arcoiris: 'Arco Iris',
  sombra: 'Sombra',
  sagrada: 'Holy',
}
export const ELEMENTOS = Object.keys(NOMBRES)
/** Estos se consiguen jugando */
export const OTROS = ELEMENTOS.filter((e) => !NATURALES.includes(e))
/** Cada fila ataca y cada columna recibe, en el orden de arriba.
 * 2: el doble. ½: la mitad. ·: lo normal */
const TABLA: Record<string, string> = {
  fuego: '·½·½·2½··½·········½·½',
  agua: '2··2·½···½·····½···½·½',
  viento: '···½½2···½·····½···½·½',
  tierra: '2½2·2½½½2½·····½···½·½',
  rayo: '·22···½··½·····½···½·½',
  planta: '½2½2···½½½½½···½···½·½',
  luz: '·······2········2··½2½',
  oscuridad: '··········22·22½½··½½½',
  veneno: '·2·2·2···½·····½½··½½½',
  estelar: '······½½2·222222½··½½½',
  gravedad: '··2··2222½·2···½½··½½½',
  tiempo: '···2·2··½½2··½½½½··½½½',
  neutro: '·········½·········½·½',
  espiritual: '·········½···22·½··½½½',
  psiquico: '·········½···22·½··½2½',
  radiante: '·········½······2··½2½',
  necrotico: '···2·22··½······2··½½2',
  stasis: '··················2½½½',
  wakfu: '·········½·······2·½½½',
  arcoiris: '222222222222·222222222',
  sombra: '·········½·········½·2',
  sagrada: '·········½·····½···½2·',
}
export type Dano = '2' | '½' | '·'
export const danoDe = (ataca: string, recibe: string) =>
  (TABLA[ataca]?.[ELEMENTOS.indexOf(recibe)] ?? '·') as Dano
export type Fusion = { clave: string; nombre: string; de: [string, string] }
/** No hay más: las parejas que faltan no se fusionan */
export const FUSIONES: Fusion[] = [
  { clave: 'vapor', nombre: 'Vapor', de: ['fuego', 'agua'] },
  { clave: 'emberstream', nombre: 'Emberstream', de: ['fuego', 'viento'] },
  { clave: 'obsidiana', nombre: 'Obsidiana', de: ['fuego', 'tierra'] },
  { clave: 'thundraze', nombre: 'Thundraze', de: ['fuego', 'rayo'] },
  { clave: 'cindrith', nombre: 'Cindrith', de: ['fuego', 'planta'] },
  { clave: 'pureza', nombre: 'Pureza', de: ['fuego', 'luz'] },
  { clave: 'infierno', nombre: 'Infierno', de: ['fuego', 'oscuridad'] },
  { clave: 'solar', nombre: 'Solar', de: ['fuego', 'estelar'] },
  { clave: 'flamberge', nombre: 'Flamberge', de: ['fuego', 'tiempo'] },
  { clave: 'ablacon', nombre: 'Ablacón', de: ['fuego', 'gravedad'] },
  { clave: 'niebla', nombre: 'Niebla', de: ['agua', 'viento'] },
  { clave: 'madera', nombre: 'Madera', de: ['agua', 'tierra'] },
  { clave: 'tormenta', nombre: 'Tormenta', de: ['agua', 'rayo'] },
  { clave: 'musgo', nombre: 'Musgo', de: ['agua', 'planta'] },
  { clave: 'prisma', nombre: 'Prisma', de: ['agua', 'luz'] },
  { clave: 'osculmar', nombre: 'Osculmar', de: ['agua', 'oscuridad'] },
  { clave: 'lunar', nombre: 'Lunar', de: ['agua', 'estelar'] },
  { clave: 'aeternis', nombre: 'Aeternis', de: ['agua', 'tiempo'] },
  { clave: 'torbellino', nombre: 'Torbellino', de: ['agua', 'gravedad'] },
  { clave: 'polvo', nombre: 'Polvo', de: ['viento', 'tierra'] },
  { clave: 'thundra', nombre: 'Thundra', de: ['viento', 'rayo'] },
  { clave: 'polen', nombre: 'Polen', de: ['viento', 'planta'] },
  { clave: 'aurora', nombre: 'Aurora', de: ['viento', 'luz'] },
  { clave: 'veloth', nombre: 'Veloth', de: ['viento', 'oscuridad'] },
  { clave: 'magnetismo', nombre: 'Magnetismo', de: ['tierra', 'rayo'] },
  { clave: 'flor', nombre: 'Flor', de: ['tierra', 'planta'] },
  { clave: 'holius', nombre: 'Holius', de: ['tierra', 'luz'] },
  { clave: 'videntra', nombre: 'Videntra', de: ['tierra', 'oscuridad'] },
  { clave: 'hidrolimo', nombre: 'Hidrolimo', de: ['tierra', 'gravedad'] },
  { clave: 'neon', nombre: 'Neón', de: ['rayo', 'luz'] },
  { clave: 'centella', nombre: 'Centella', de: ['rayo', 'oscuridad'] },
  { clave: 'fulgorion', nombre: 'Fulgorion', de: ['rayo', 'estelar'] },
  { clave: 'fotosintesis', nombre: 'Fotosíntesis', de: ['planta', 'luz'] },
  { clave: 'vidrano', nombre: 'Vidrano', de: ['planta', 'oscuridad'] },
  { clave: 'galaxea', nombre: 'Galaxea', de: ['planta', 'estelar'] },
  { clave: 'eonsap', nombre: 'Eonsap', de: ['planta', 'tiempo'] },
  { clave: 'eclipse', nombre: 'Eclipse', de: ['luz', 'oscuridad'] },
  { clave: 'radiance', nombre: 'Radiance', de: ['luz', 'estelar'] },
  { clave: 'genesis', nombre: 'Génesis', de: ['luz', 'tiempo'] },
  { clave: 'starshade', nombre: 'Starshade', de: ['oscuridad', 'estelar'] },
  { clave: 'apocalipsis', nombre: 'Apocalipsis', de: ['oscuridad', 'tiempo'] },
  { clave: 'vacio', nombre: 'Vacío', de: ['tiempo', 'gravedad'] },
].map((f) => ({ ...f, de: f.de as [string, string] }))
/** Los que se fusionan con alguno */
export const FUSIONABLES = ELEMENTOS.filter((e) =>
  FUSIONES.some((f) => f.de.includes(e)),
)
export const CON_DIBUJO = new Set([...ELEMENTOS, ...FUSIONES.map((f) => f.clave)])
export const esFusion = (clave: string) => FUSIONES.some((f) => f.clave === clave)
export const nombreDeElemento = (clave: string) =>
  NOMBRES[clave] ??
  FUSIONES.find((f) => f.clave === clave)?.nombre ??
  DE_LA_CALCULADORA[clave] ??
  clave
