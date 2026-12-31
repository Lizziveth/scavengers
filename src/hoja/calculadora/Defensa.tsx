import { fuentesDe, recibir, SIN_GOLPE } from '../../lib/calculadora/defensa.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { AdondeVa } from './AdondeVa.tsx'
import { Golpe } from './Golpe.tsx'
import { Inmunidades, Reducciones } from './Reducciones.tsx'
import { VidaYSP } from './VidaySP.tsx'
/** El golpe que hay escrito y lo que queda de él */
function alDefender(c: Calculadora) {
  const golpe = c.hoja.ajustes.golpe ?? SIN_GOLPE
  const fuentes = fuentesDe(c.hoja, c.combate)
  return { golpe, fuentes, recibido: recibir(golpe, fuentes, c.combate) }
}
export function GolpeRecibido({ c }: { c: Calculadora }) {
  const { golpe, recibido } = alDefender(c)
  return <Golpe c={c} golpe={golpe} recibido={recibido} />
}
export function Defensa({ c, edita }: { c: Calculadora; edita?: () => void }) {
  const { fuentes, recibido } = alDefender(c)
  return (
    <div className="apartados">
      <AdondeVa c={c} golpe={Math.round(recibido.queda)} />
      <VidaYSP c={c} />
      <Reducciones c={c} fuentes={fuentes} recibido={recibido} edita={edita} />
      <Inmunidades c={c} edita={edita} />
    </div>
  )
}
