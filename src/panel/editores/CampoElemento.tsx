import { NOMBRES_DE_ELEMENTOS } from '../../lib/hoja/elementalista.ts'
import { CampoTexto } from '../../piezas/Campo.tsx'
/** De qué elemento es una habilidad o un fit. Sugiere los nombres al escribir */
export function CampoElemento({ valor }: { valor?: string | null }) {
  return (
    <>
      <CampoTexto
        etiqueta="Elemento. Un elementalista solo lo ve si lo tiene"
        name="elemento"
        list="elementos"
        defaultValue={valor ?? ''}
      />
      <datalist id="elementos">
        {NOMBRES_DE_ELEMENTOS.map((e) => (
          <option key={e} value={e} />
        ))}
      </datalist>
    </>
  )
}
