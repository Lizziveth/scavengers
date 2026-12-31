import { enCombate } from '../../lib/calculadora/combate.ts'
import { sinError, type Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import {
  alCambiar,
  ARMAS,
  nombreDe,
  PUESTOS,
  textoDeBonos,
} from '../../lib/hoja/equipo.ts'
import type { Objeto } from '../../lib/hoja/tipos.ts'
import { numero } from '../../lib/numeros.ts'
import { Fila } from '../../piezas/Caja.tsx'
import { Condicion } from '../../piezas/Condicion.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
type Props = { c: Calculadora; abre: () => void; conDano?: boolean }
export function Armas({ c, abre, conDano }: Props) {
  const { hoja, mods, ronda, elegida } = c
  const { equipa } = useAcciones(hoja)
  const sp = hoja.recursos.sp?.nombre
  const armas = hoja.objetos
    .filter((o) => ARMAS.includes(o.puesto ?? ''))
    .sort((a, b) => Number(b.equipado) - Number(a.equipado))
  /** El daño de la habilidad elegida si te pones esta arma */
  function conElla(o: Objeto) {
    if (!elegida || !conDano || o.equipado) return ''
    const objetos = alCambiar(hoja.objetos, o, o.puesto)
    const cuenta = c.cuenta(elegida, enCombate({ ...hoja, objetos }, mods, ronda))
    if (!sinError(cuenta)) return ''
    return `. Con ella, ${numero(cuenta.normal ?? cuenta.critico ?? 0)} de daño`
  }
  return (
    <section>
      <Fila reparte="space-between">
        <h2 className="t-subtitulo">Equipo</h2>
        <Accion onClick={abre}>Cambiar las {PUESTOS.length} piezas</Accion>
      </Fila>
      <p className="t-dato suave">Lo que cambies aquí cambia en toda la hoja.</p>
      <div style={{ paddingTop: 8 }}>
        {armas.map((o) => (
          <Condicion
            key={o.id}
            nombre={nombreDe(o)}
            texto={textoDeBonos(o, sp, !conDano) + conElla(o)}
            encendida={o.equipado}
            cambia={(si) => equipa(o, si ? o.puesto : null)}
          />
        ))}
      </div>
    </section>
  )
}
