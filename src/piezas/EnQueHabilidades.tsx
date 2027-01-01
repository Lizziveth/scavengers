import type { Elegida, Formulario } from '../lib/calculadora/formulario.ts'
import { ETIQUETAS, type ClaseDeAmbito } from '../lib/calculadora/tipos.ts'
import { Elegidas } from './Elegidas.tsx'
import { Selector, type Opcion } from './Selector.tsx'
const DONDE: Record<Formulario['donde'], string> = {
  todas: 'En todas',
  etiquetas: 'Solo unos tipos',
  grupo: 'Solo unas clases o grupos',
  origen: 'Toda una rama, con sus evoluciones',
  habilidad: 'Solo unas habilidades',
}
const ANADIR: Record<ClaseDeAmbito, string> = {
  etiquetas: 'Añadir tipo',
  grupo: 'Añadir clase o grupo',
  origen: 'Añadir rama',
  habilidad: 'Añadir habilidad',
}
type Props = {
  f: Pick<Formulario, 'donde' | 'elegidas'>
  cambia: (cambios: Pick<Formulario, 'donde' | 'elegidas'>) => void
  /** Además de los tipos: clases y, en la hoja, grupos y habilidades */
  listas: Partial<Record<ClaseDeAmbito, Opcion[]>>
  error?: string
}
const clave = ([clase, valor]: Elegida) => `${clase}:${valor}`
/** En qué habilidades cuenta un efecto. Se pueden escoger varias, y de varias listas */
export function EnQueHabilidades({ f, cambia, listas, error }: Props) {
  const { donde, elegidas } = f
  const todas = { etiquetas: Object.entries(ETIQUETAS), ...listas }
  const suyas = (clase: ClaseDeAmbito) =>
    (todas[clase] ?? []).map((o) => (typeof o === 'string' ? ([o, o] as const) : o))
  const texto = ([clase, valor]: Elegida) =>
    suyas(clase).find(([v]) => v === valor)?.[1] ?? valor
  const pon = (nuevas: Elegida[], clase = donde) =>
    cambia({ donde: clase, elegidas: nuevas })
  /** La lista de la que se añade */
  const lista = (clase: ClaseDeAmbito, etiqueta: string, vacio: string) => (
    <Elegidas
      etiqueta={etiqueta}
      vacio={elegidas.length ? 'Añade otra' : vacio}
      opciones={suyas(clase).filter(
        ([v]) => !elegidas.some((x) => clave(x) === clave([clase, v])),
      )}
      elegidas={elegidas.map((x) => ({ clave: clave(x), texto: texto(x) }))}
      anade={(v) => pon([...elegidas, [clase, v]], clase)}
      quita={(c) => {
        const quedan = elegidas.filter((x) => clave(x) !== c)
        pon(quedan, donde)
      }}
      error={error}
    />
  )
  return (
    <>
      <Selector
        etiqueta="En qué habilidades"
        opciones={Object.entries(DONDE).filter(
          ([d]) => d === 'todas' || d === donde || d in todas,
        )}
        value={donde}
        onChange={(e) => {
          const nuevo = e.target.value as Formulario['donde']
          pon(nuevo === 'todas' ? [] : elegidas, nuevo)
        }}
      />
      {donde !== 'todas' && lista(donde, ANADIR[donde], 'Elige una o varias')}
    </>
  )
}
