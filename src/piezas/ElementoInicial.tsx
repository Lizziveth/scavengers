import { inicialesCon, useUsos } from '../lib/mecanicas/usos.ts'
import { EligeElementos } from './Elemento.tsx'
type Props = { elegido: string[]; elige: (elegido: string[]) => void }
/** El de un elementalista al empezar: uno de los que deja el GM */
export function ElementoInicial({ elegido, elige }: Props) {
  const { naturales, otros } = inicialesCon(useUsos().usos)
  const p = { elegidos: elegido, cambia: elige, soloUno: true }
  return (
    <>
      {naturales.length > 0 && (
        <EligeElementos titulo="Elemento inicial" lista={naturales} {...p} />
      )}
      {otros.length > 0 && <EligeElementos titulo="Otros" lista={otros} {...p} />}
    </>
  )
}
