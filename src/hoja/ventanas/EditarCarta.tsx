import { useActionState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { nombreDe, SIN_COLOCAR, type cartasDe } from '../../lib/hoja/equipo.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
export type Colocada = ReturnType<typeof cartasDe>[number]
type Props = { hoja: Hoja; colocada?: Colocada; cierra: () => void }
export function EditarCarta({ hoja, colocada, cierra }: Props) {
  const { guardaCartas, haz } = useAcciones(hoja)
  const suelta = hoja.objetos.find((o) => o.puesto === SIN_COLOCAR)
  /** Las piezas con una ranura libre, y la suya aunque esté llena */
  const piezas = hoja.objetos.filter(
    (o) =>
      o.puesto !== SIN_COLOCAR && (o === colocada?.objeto || o.cartas.includes(null)),
  )
  const actual = colocada?.objeto.puesto === SIN_COLOCAR ? '' : colocada?.objeto.id
  /** Cada objeto sin esa carta */
  const sin = (id: number) => {
    const o = hoja.objetos.find((x) => x.id === id)
    const cartas = [...(o?.cartas ?? [])]
    if (colocada && colocada.objeto.id === id) {
      if (o?.puesto === SIN_COLOCAR) cartas.splice(colocada.ranura, 1)
      else cartas[colocada.ranura] = null
    }
    return cartas
  }
  const [error, guarda] = useActionState(async (_: string, datos: FormData) => {
    const texto = (campo: string) => String(datos.get(campo)).trim()
    const carta = { nombre: texto('nombre'), efecto: texto('efecto') }
    if (!carta.nombre) return 'Falta el nombre'
    const destino = Number(texto('pieza')) || suelta?.id
    if (!destino) {
      const orden = supabase.from('personaje_objetos').insert({
        personaje_id: hoja.id,
        nombre: 'Cartas sin colocar',
        puesto: SIN_COLOCAR,
        cartas: [carta],
      })
      if (await haz(orden, `${carta.nombre} guardada`)) cierra()
      return ''
    }
    const cartas = sin(destino)
    const hueco =
      colocada?.objeto.id === destino && actual ? colocada.ranura : cartas.indexOf(null)
    if (hueco < 0) cartas.push(carta)
    else cartas[hueco] = carta
    const cambios = [{ id: destino, cartas }]
    if (colocada && colocada.objeto.id !== destino) {
      cambios.push({ id: colocada.objeto.id, cartas: sin(colocada.objeto.id) })
    }
    if (await guardaCartas(cambios, `${carta.nombre} guardada`)) cierra()
    return ''
  }, '')
  async function borra() {
    if (!colocada) return
    const { id } = colocada.objeto
    const bien = `${colocada.carta.nombre} borrada`
    if (await guardaCartas([{ id, cartas: sin(id) }], bien)) cierra()
  }
  return (
    <Ventana titulo={colocada ? 'Editar carta' : 'Añadir carta'} cierra={cierra}>
      <form action={guarda}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={colocada?.carta.nombre}
            error={error}
          />
          <CampoLargo
            etiqueta="Qué hace"
            name="efecto"
            defaultValue={colocada?.carta.efecto}
          />
          <Selector
            etiqueta="Pieza"
            name="pieza"
            vacio="Sin colocar"
            defaultValue={actual}
            opciones={piezas.map((o) => [String(o.id), nombreDe(o)] as const)}
          />
          <PieDeVentana>
            {colocada && <Boton onClick={borra}>Borrar</Boton>}
            <Boton type="submit" tipo="primario">
              Guardar carta
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
