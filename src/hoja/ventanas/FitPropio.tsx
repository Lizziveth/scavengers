import { useActionState, useState } from 'react'
import { useSWRConfig } from 'swr'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { porEvolucion } from '../../lib/hoja/naturales.ts'
import { useFits } from '../../lib/hoja/pedir.ts'
import type { Fit, Hoja } from '../../lib/hoja/tipos.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const DE = 'Evolución de '
/** Los errores que se arreglan en el formulario */
const ERRORES: Record<string, string> = {
  '23505': 'Ya hay un fit con ese nombre. Ponle otro',
  '22023': 'Falta el nombre o qué hace, o son demasiado largos',
}
type Props = { hoja: Hoja; fit?: Fit; nombre?: string; cierra: () => void }
/** Crea un fit natural desde la hoja, o cambia uno que se creó en ella */
export function FitPropio({ hoja, fit, nombre: empieza = '', cierra }: Props) {
  const { haz, quitaFit } = useAcciones(hoja)
  const { mutate } = useSWRConfig()
  const { data: fits = [] } = useFits('natural')
  const [nombre, setNombre] = useState(fit?.nombre ?? empieza)
  const [peso, setPeso] = useState(fit?.peso ?? 1)
  const [efecto, setEfecto] = useState(fit?.efecto ?? '')
  const [de, setDe] = useState(
    fit?.requisito?.startsWith(DE) ? fit.requisito.slice(DE.length) : '',
  )
  const [error, guarda, guardando] = useActionState(async () => {
    const r = await supabase.rpc('guarda_fit_propio', {
      hoja: hoja.id,
      cual: fit?.id ?? null,
      su_nombre: nombre,
      su_peso: Math.round(peso),
      su_efecto: efecto,
      evolucion_de: de || null,
    })
    const suyo = ERRORES[r.error?.code ?? '']
    if (suyo) return suyo
    const bien = `${nombre.trim()} ${fit ? 'guardado' : 'añadido a la hoja'}`
    if (await haz(Promise.resolve(r), bien)) {
      mutate(['fits', 'natural'])
      cierra()
    }
    return ''
  }, '')
  return (
    <Ventana titulo={fit ? fit.nombre : 'Crear fit natural'} cierra={cierra}>
      <form action={guarda}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Nombre"
            value={nombre}
            error={error}
            required
            maxLength={80}
            onChange={(e) => setNombre(e.target.value)}
          />
          <CampoNumero etiqueta="Peso" valor={peso} cambia={setPeso} />
          <Selector
            etiqueta="Evolución de, si viene de otro"
            vacio="De ninguno"
            opciones={porEvolucion(fits)
              .filter((f) => f.id !== fit?.id)
              .map((f) => f.nombre)}
            value={de}
            onChange={(e) => setDe(e.target.value)}
          />
          <CampoLargo
            etiqueta="Qué hace"
            value={efecto}
            required
            rows={4}
            maxLength={3000}
            onChange={(e) => setEfecto(e.target.value)}
          />
          <p className="t-dato suave">
            {hoja.oculta
              ? 'Como el personaje está oculto, el fit no sale en Mecánicas.'
              : 'Sale también en Mecánicas, y los demás pueden escogerlo.'}
          </p>
          <PieDeVentana>
            {fit ? (
              <Boton onClick={async () => (await quitaFit(fit)) && cierra()}>
                Quitar de la hoja
              </Boton>
            ) : (
              <Boton onClick={cierra}>Cancelar</Boton>
            )}
            <Boton type="submit" tipo="primario" cargando={guardando && 'Guardando…'}>
              {fit ? 'Guardar fit' : 'Crear fit'}
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
