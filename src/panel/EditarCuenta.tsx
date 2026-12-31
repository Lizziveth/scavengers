import { useState } from 'react'
import { useGuardaCuenta, type Cuenta } from '../lib/cuentas.ts'
import type { EnLista } from '../lib/hoja/lista.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Filtro } from '../piezas/Filtro.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../piezas/Ventana.tsx'
const ROLES = [
  ['jugador', 'Jugador: edita sus hojas'],
  ['gm', 'GM: lo edita todo'],
] as const
type Props = {
  cuenta: Cuenta
  personajes: EnLista[]
  /** Es la tuya: no puedes quitarte el mando a ti mismo */
  tuya: boolean
  cierra: () => void
}
export function EditarCuenta({ cuenta, personajes, tuya, cierra }: Props) {
  const guarda = useGuardaCuenta()
  const suyas = personajes.filter((p) => p.dueno === cuenta.id).map((p) => p.id)
  const [hojas, setHojas] = useState(suyas)
  async function alGuardar(campos: FormData) {
    const rol = tuya ? cuenta.rol : (campos.get('rol') as Cuenta['rol'])
    const nombre = String(campos.get('nombre')).trim()
    const lleva = hojas.filter((id) => !suyas.includes(id))
    const deja = suyas.filter((id) => !hojas.includes(id))
    if (await guarda(cuenta, { nombre, rol }, { lleva, deja })) cierra()
  }
  return (
    <Ventana titulo={cuenta.nombre} cierra={cierra}>
      <form action={alGuardar}>
        <Columna g={16}>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={cuenta.nombre}
            required
          />
          <Selector
            etiqueta="Qué puede hacer"
            name="rol"
            opciones={ROLES}
            defaultValue={cuenta.rol}
            disabled={tuya}
          />
          <Columna g={8}>
            <span>Hojas que lleva</span>
            <Fila g={8} style={{ flexWrap: 'wrap' }}>
              {personajes.map((p) => {
                const esta = hojas.includes(p.id)
                return (
                  <Filtro
                    key={p.id}
                    activo={esta}
                    alPulsar={() =>
                      setHojas(
                        esta ? hojas.filter((id) => id !== p.id) : [...hojas, p.id],
                      )
                    }
                  >
                    {p.nombre}
                  </Filtro>
                )
              })}
            </Fila>
            <p className="t-dato suave">
              Una hoja solo la lleva una persona. Si era de otra, cambia de manos.
            </p>
          </Columna>
          <PieDeVentana>
            <Boton onClick={cierra}>Cancelar</Boton>
            <Boton type="submit" tipo="primario">
              Guardar cuenta
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
