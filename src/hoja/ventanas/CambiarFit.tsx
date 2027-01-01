import { useAcciones } from '../../lib/hoja/acciones.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { FitPropio } from './FitPropio.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Props = { hoja: Hoja; suyo: Hoja['fits'][number]; cierra: () => void }
export function CambiarFit({ hoja, suyo, cierra }: Props) {
  const { cambiaFit, quitaFit } = useAcciones(hoja)
  const { fit } = suyo
  async function guarda(datos: FormData) {
    const texto = (campo: string) => String(datos.get(campo)).trim()
    const efecto = texto('efecto')
    const cambios = {
      requisito: texto('requisito') || null,
      efecto: efecto && efecto !== fit.efecto ? efecto : null,
    }
    if (await cambiaFit(fit, cambios)) cierra()
  }
  if (fit.tipo === 'natural' && fit.creada_en === hoja.id) {
    return <FitPropio hoja={hoja} fit={fit} cierra={cierra} />
  }
  return (
    <Ventana titulo={fit.nombre} cierra={cierra}>
      <form action={guarda}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Cómo lo conseguiste"
            name="requisito"
            defaultValue={suyo.requisito ?? ''}
            placeholder="100, 300, nivel 127…"
          />
          {fit.tipo === 'estadistica' && (
            <p className="t-dato suave">
              Si lo conseguiste de otra forma, escríbelo: «Orbe», «Nivel 90»… Así no
              gasta puntos.
            </p>
          )}
          <CampoLargo
            etiqueta="Qué hace en tu hoja"
            name="efecto"
            defaultValue={suyo.efecto ?? fit.efecto}
          />
          <PieDeVentana>
            <Boton onClick={async () => (await quitaFit(fit)) && cierra()}>
              Quitar de la hoja
            </Boton>
            <Boton type="submit" tipo="primario">
              Guardar fit
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
