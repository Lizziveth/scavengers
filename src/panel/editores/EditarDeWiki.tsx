import type { Conjunto } from '../../lib/hoja/conjuntos.ts'
import { tabla as desde, usePide } from '../../lib/mecanicas/pedir.ts'
import type {
  FitDeWiki,
  HabilidadDeWiki,
  ObjetoDeWiki,
  OrigenEntero,
  Pagina,
} from '../../lib/mecanicas/tipos.ts'
import { EditarConjuntoDeWiki } from './EditarConjuntoDeWiki.tsx'
import { EditarFitDeWiki } from './EditarFitDeWiki.tsx'
import { EditarHabilidadDeWiki } from './EditarHabilidadDeWiki.tsx'
import { EditarObjetoDeWiki } from './EditarObjetoDeWiki.tsx'
import { EditarOrigen } from './EditarOrigen.tsx'
import { EditarPagina } from './EditarPagina.tsx'
type Props = {
  /** origenes-12 para editar, nueva-clase para crear */
  cual: string
  cierra: () => void
}
/** Busca qué hay que editar y abre su formulario */
export function EditarDeWiki({ cual, cierra }: Props) {
  const [tabla, resto] = cual.split('-')
  const nueva = tabla === 'nueva'
  const { data } = usePide(nueva ? null : ['de-wiki', tabla, resto], () =>
    desde(tabla).eq('id', resto).returns<unknown[]>(),
  )
  const cosa = data?.[0]
  if (!nueva && !cosa) return null
  switch (nueva ? resto : tabla) {
    case 'clase':
    case 'raza':
    case 'poder':
      return <EditarOrigen tipo={resto as OrigenEntero['tipo']} cierra={cierra} />
    case 'origenes':
      return <EditarOrigen cosa={cosa as OrigenEntero} cierra={cierra} />
    case 'regla':
    case 'estado':
    case 'termino':
      return <EditarPagina tipo={resto as Pagina['tipo']} cierra={cierra} />
    case 'paginas':
      return <EditarPagina cosa={cosa as Pagina} cierra={cierra} />
    case 'objeto':
    case 'objetos':
      return <EditarObjetoDeWiki cosa={cosa as ObjetoDeWiki} cierra={cierra} />
    case 'conjunto':
    case 'conjuntos':
      return <EditarConjuntoDeWiki cosa={cosa as Conjunto} cierra={cierra} />
    case 'fit':
    case 'fits':
      return <EditarFitDeWiki cosa={cosa as FitDeWiki} cierra={cierra} />
    case 'habilidad':
    case 'habilidades':
      return <EditarHabilidadDeWiki cosa={cosa as HabilidadDeWiki} cierra={cierra} />
    default:
      return null
  }
}
