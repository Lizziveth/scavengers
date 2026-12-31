import { limites, tiradaDe, tirar } from '../../lib/calculadora/dados.ts'
import type { PasoDeCuenta } from '../../lib/calculadora/cuenta.ts'
import { textoDeCambio } from '../../lib/calculadora/describir.ts'
import { escribir } from '../../lib/calculadora/escribir.ts'
import {
  sinError,
  type Calculadora,
  type Fila as Una,
} from '../../lib/calculadora/useCalculadora.ts'
import { conMayuscula, esDado } from '../../lib/formulas/probar.ts'
import { numero } from '../../lib/numeros.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Chip } from '../../piezas/Etiqueta.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Paso, RomboDeResultado } from './Pasos.tsx'
/** Baja hasta la tabla y deja el cursor en su buscador */
function vaALaTabla() {
  const tabla = document.getElementById('habilidades')
  tabla?.scrollIntoView({ block: 'start' })
  tabla?.closest('section')?.querySelector('input')?.focus({ preventScroll: true })
}
export function Elegida({ c, x }: { c: Calculadora; x: Una }) {
  const { habilidad: h } = x
  const cuenta = c.cuenta(x)
  const cabecera = (
    <Fila reparte="space-between" g={16}>
      <Columna style={{ minWidth: 0 }}>
        <Fila g={16}>
          <h2 className="t-titulo-medio">{h.nombre}</h2>
          <Chip tipo={h.tipo} />
        </Fila>
        <span className="t-dato suave">{x.lugar}</span>
      </Columna>
      <Boton bajo onClick={vaALaTabla}>
        Cambiar habilidad
      </Boton>
    </Fila>
  )
  if (!sinError(cuenta)) {
    return (
      <div className="cuenta-y-rombo">
        <RomboDeResultado arriba="Daño" n={null} abajo="Sin resultado" />
        <div className="elegida">
          {cabecera}
          <p className="error">{cuenta.error}. Cámbiala en Habilidades, con Editar.</p>
        </div>
      </div>
    )
  }
  const { pide, datos, pasos, normal, critico, aparte } = cuenta
  const cura = h.tipo === 'cura'
  const conTirada = pide.filter((d) => tiradaDe(d, h.datos))
  const tope = Math.max(...pasos.map((p) => p.queda), 1)
  const detalle = (p: PasoDeCuenta) =>
    p.detalle || escribir(cuenta.arbol, datos, c.combate.porDado)
  function tiraTodo() {
    const nuevos = conTirada.map((d) => [d, tirar(tiradaDe(d, h.datos)!) ?? 0])
    c.apunta(x, { ...datos, ...Object.fromEntries(nuevos) })
  }
  /** Un 11 en un 1D10 avisa, pero no se prohíbe: puede haber una regla que lo dé */
  function fuera(d: string) {
    if (!esDado(d)) return undefined
    const [de, a] = limites(d)
    return datos[d] < de || datos[d] > a ? `De ${de} a ${a}` : undefined
  }
  return (
    <div className="cuenta-y-rombo">
      <RomboDeResultado
        arriba={cura ? 'Cura' : 'Daño'}
        n={normal ?? critico}
        abajo={
          normal === null
            ? 'Solo con crítico'
            : critico === null
              ? 'No puede ser crítico'
              : `Crítico ${numero(critico)}`
        }
      />
      <div className="elegida">
        {cabecera}
        {pide.length > 0 && (
          <Fila g={16} alinea="flex-end" style={{ flexWrap: 'wrap' }}>
            {pide.map((d) => {
              const tirada = tiradaDe(d, h.datos)
              const corto = !tirada || tirada === d
              return (
                <div key={d} style={{ width: corto ? 96 : 136 }}>
                  <CampoNumero
                    etiqueta={conMayuscula(corto ? d : `${d}, ${tirada}`)}
                    valor={datos[d]}
                    error={fuera(d)}
                    cambia={(n) => c.apunta(x, { ...datos, [d]: n }, false)}
                    onBlur={() => c.apunta(x, datos)}
                  />
                </div>
              )
            })}
            {conTirada.length > 0 && (
              <Boton tipo="primario" onClick={tiraTodo}>
                Tirar los dados
              </Boton>
            )}
          </Fila>
        )}
        <ol className="pasos" aria-label="La cuenta, paso a paso">
          {pasos.map((p, i) => (
            <Paso
              key={p.titulo}
              titulo={p.titulo}
              detalle={detalle(p)}
              cambio={textoDeCambio(p.cambio)}
              antes={i ? pasos[i - 1].queda : p.queda}
              queda={p.queda}
              tope={tope}
            />
          ))}
        </ol>
        {aparte.map((a) => (
          <p key={a.por} className="t-dato suave">
            <b>+{numero(a.n)}</b> {a.texto}, por {a.por}.
          </p>
        ))}
      </div>
    </div>
  )
}
