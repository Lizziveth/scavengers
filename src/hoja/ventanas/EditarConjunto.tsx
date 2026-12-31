import { useGuardarHoja } from '../../lib/hoja/guardar.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
/** cual: su sitio en la lista. Sin él, es uno nuevo */
type Props = { hoja: Hoja; cual?: number; cierra: () => void }
export function EditarConjunto({ hoja, cual, cierra }: Props) {
  const guardar = useGuardarHoja(hoja)
  const lista = hoja.ajustes.conjuntos ?? []
  const este = cual === undefined ? undefined : lista[cual]
  async function pon(conjuntos: typeof lista) {
    if (await guardar({ ajustes: { ...hoja.ajustes, conjuntos } })) cierra()
  }
  function guarda(datos: FormData) {
    const texto = (campo: string) => String(datos.get(campo)).trim()
    const nuevo = {
      nombre: texto('nombre'),
      piezas: texto('piezas'),
      efecto: texto('efecto'),
    }
    return pon(este ? lista.map((c) => (c === este ? nuevo : c)) : [...lista, nuevo])
  }
  return (
    <Ventana titulo={este ? 'Editar conjunto' : 'Añadir conjunto'} cierra={cierra}>
      <form action={guarda}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={este?.nombre}
            required
          />
          <CampoTexto
            etiqueta="Cuántas piezas pide"
            name="piezas"
            defaultValue={este?.piezas}
            placeholder="5 piezas"
          />
          <CampoLargo etiqueta="Qué hace" name="efecto" defaultValue={este?.efecto} />
          <PieDeVentana>
            {este && (
              <Boton onClick={() => pon(lista.filter((c) => c !== este))}>Borrar</Boton>
            )}
            <Boton type="submit" tipo="primario">
              Guardar conjunto
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
