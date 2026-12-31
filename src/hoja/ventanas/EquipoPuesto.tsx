import { useAcciones } from '../../lib/hoja/acciones.ts'
import {
  ARMAS,
  equipadoEn,
  nombreDe,
  paraPuesto,
  PUESTOS,
  textoDeBonos,
} from '../../lib/hoja/equipo.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Condicion } from '../../piezas/Condicion.tsx'
import { Panel } from '../../piezas/Panel.tsx'
import '../../piezas/Campo.css'
import '../../piezas/Dato.css'
const ACCESORIOS = PUESTOS.filter((p) => p.startsWith('Accesorio'))
const ARMADURA = PUESTOS.filter((p) => !ARMAS.includes(p) && !ACCESORIOS.includes(p))
export function EquipoPuesto({ hoja, cierra }: { hoja: Hoja; cierra: () => void }) {
  const { equipa } = useAcciones(hoja)
  const { objetos } = hoja
  const llenos = objetos.filter((o) => o.equipado).length
  const armas = objetos
    .filter((o) => ARMAS.includes(o.puesto ?? ''))
    .sort((a, b) => Number(b.equipado) - Number(a.equipado))
  const lista = (puestos: readonly string[]) => (
    <Columna g={8}>
      {puestos.map((p) => {
        const puesto = equipadoEn(objetos, p)
        const posibles = paraPuesto(objetos, p).filter(
          (o) => !o.equipado || o === puesto,
        )
        return (
          <div key={p} className="dato editable">
            <label htmlFor={`hueco-${p}`} className="suave">
              {p}
            </label>
            <select
              id={`hueco-${p}`}
              className="hueco"
              value={puesto?.id ?? ''}
              onChange={(e) => {
                const nuevo = posibles.find((o) => o.id === Number(e.target.value))
                if (nuevo) equipa(nuevo, p)
                else if (puesto) equipa(puesto, null)
              }}
            >
              <option value="">Nada puesto</option>
              {posibles.map((o) => (
                <option key={o.id} value={o.id}>
                  {nombreDe(o)}
                </option>
              ))}
            </select>
          </div>
        )
      })}
    </Columna>
  )
  return (
    <Panel
      titulo="Equipo puesto"
      nota={`${llenos} de ${PUESTOS.length}`}
      cierra={cierra}
      ancho={560}
      g={24}
      pie={
        <Fila llena reparte="flex-end">
          <Boton onClick={cierra}>Cerrar</Boton>
        </Fila>
      }
    >
      <p className="suave">
        Lo que cambies aquí cambia también en Inventario y en Básico.
      </p>
      {armas.length > 0 && (
        <Columna g={12}>
          <h3 className="t-boton">Armas</h3>
          <div>
            {armas.map((o) => (
              <Condicion
                key={o.id}
                nombre={nombreDe(o)}
                texto={textoDeBonos(o, hoja.recursos.sp?.nombre)}
                encendida={o.equipado}
                cambia={(si) => equipa(o, si ? o.puesto : null)}
              />
            ))}
          </div>
        </Columna>
      )}
      <Columna g={12}>
        <h3 className="t-boton">Armadura</h3>
        {lista(ARMADURA)}
      </Columna>
      <Columna g={12}>
        <h3 className="t-boton">Accesorios</h3>
        {lista(ACCESORIOS)}
      </Columna>
    </Panel>
  )
}
