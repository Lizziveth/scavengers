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
import { PorElemento } from './PorElemento.tsx'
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
  const { datos, pasos, normal, critico, aparte } = cuenta
  const cura = h.tipo === 'cura'
  const pide = [
    ...cuenta.pide.map((clave) => {
      const tirada = tiradaDe(clave, h.datos)
      const corto = !tirada || tirada === clave
      return { clave, tirada, nombre: corto ? clave : `${clave}, ${tirada}` }
    }),
    ...cuenta.deMods.map((d) => ({ clave: d.clave, tirada: d.dado, nombre: d.clave })),
  ]
  const conTirada = pide.filter((d) => d.tirada)
  const tope = Math.max(...pasos.map((p) => p.queda), 1)
  const detalle = (p: PasoDeCuenta) =>
    p.detalle || escribir(cuenta.arbol, datos, c.combate.porDado)
  function tiraTodo() {
    const nuevos = conTirada.map((d) => [d.clave, tirar(d.tirada!) ?? 0])
    c.apunta(x, { ...datos, ...Object.fromEntries(nuevos) })
  }
  /** Un 11 en un 1D10 avisa, pero no se prohíbe: puede haber una regla que lo dé */
  function fuera({ clave, tirada }: (typeof pide)[number]) {
    if (!tirada || !esDado(tirada)) return undefined
    const [de, a] = limites(tirada)
    return datos[clave] < de || datos[clave] > a ? `De ${de} a ${a}` : undefined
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
              const { clave, nombre } = d
              return (
                <div key={clave} style={{ width: nombre.length < 8 ? 96 : 136 }}>
                  <CampoNumero
                    etiqueta={conMayuscula(nombre)}
                    valor={datos[clave]}
                    error={fuera(d)}
                    cambia={(n) => c.apunta(x, { ...datos, [clave]: n }, false)}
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
        {!cura && (
          <PorElemento
            por={c.porElemento(x)}
            cambia={(por) => c.ajusta({ ventaja: { de: h.nombre, por } })}
            textos={['Normal', 'Ventaja, ×2', 'Desventaja, ½']}
          />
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
