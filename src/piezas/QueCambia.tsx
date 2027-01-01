import { gruposPara } from '../lib/calculadora/formulario.ts'
import type { Que } from '../lib/calculadora/tipos.ts'
import { Selector } from './Selector.tsx'
type Props = { que: Que; cambia: (que: Que) => void }
/** Qué cambia un efecto. Al elegir Estadística, sale al lado cuál */
export function QueCambia({ que, cambia }: Props) {
  const { grupos, grupo } = gruposPara(que)
  const primero = (
    <Selector
      etiqueta="Qué cambia"
      opciones={grupos.map((g) => g.texto)}
      value={grupo.texto}
      onChange={(e) => {
        const nuevo = grupos.find((g) => g.texto === e.target.value)
        if (nuevo) cambia(nuevo.cuales[0][0])
      }}
    />
  )
  if (!grupo.al_lado) return primero
  return (
    <div className="mitades">
      {primero}
      <Selector
        etiqueta={grupo.al_lado}
        opciones={grupo.cuales}
        value={que}
        onChange={(e) => cambia(e.target.value as Que)}
      />
    </div>
  )
}
