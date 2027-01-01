import {
  ALCANCES,
  CLASES,
  ELEMENTOS,
  FORMAS,
  OTROS_TIPOS,
  type Recibido,
} from '../../lib/calculadora/defensa.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import type { Golpe as Datos } from '../../lib/hoja/tipos.ts'
import { numero, porcentaje } from '../../lib/numeros.ts'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { Paso, RomboDeResultado } from './Pasos.tsx'
import { PorElemento } from './PorElemento.tsx'
type Props = { c: Calculadora; golpe: Datos; recibido: Recibido }
export function Golpe({ c, golpe, recibido }: Props) {
  const cambia = (cambios: Partial<Datos>) =>
    c.ajusta({ golpe: { ...golpe, ...cambios } })
  const elemento = (i: number, nombre: string) => (
    <Selector
      etiqueta={nombre}
      vacio="Ninguno"
      opciones={Object.entries({ ...ELEMENTOS, ...OTROS_TIPOS })}
      value={golpe.elementos[i] ?? ''}
      onChange={(e) =>
        cambia({
          elementos: [0, 1].map((n) =>
            n === i ? e.target.value : (golpe.elementos[n] ?? ''),
          ),
        })
      }
    />
  )
  const { pasos, queda } = recibido
  const menos = Math.round(100 - porcentaje(queda, golpe.cuanto))
  return (
    <div className="cuenta-y-rombo">
      <RomboDeResultado
        arriba="Recibes"
        n={queda}
        abajo={
          !golpe.cuanto
            ? 'Escribe cuánto te pegan'
            : queda > golpe.cuanto
              ? `${numero((queda / golpe.cuanto - 1) * 100)} % más`
              : `Reduces el ${menos} %`
        }
      />
      <div className="elegida">
        <h2 className="t-titulo-medio">Golpe recibido</h2>
        <Columna g={16}>
          <div className="tercios">
            <CampoNumero
              etiqueta="Cuánto te pegan"
              valor={golpe.cuanto}
              decimales={0}
              cambia={(n) => c.prueba({ golpe: { ...golpe, cuanto: Math.max(0, n) } })}
              onBlur={() => cambia({})}
            />
            <Selector
              etiqueta="Clase de daño"
              opciones={Object.entries(CLASES)}
              value={golpe.clase}
              onChange={(e) => cambia({ clase: e.target.value as Datos['clase'] })}
            />
            <Selector
              etiqueta="Alcance"
              opciones={Object.entries(ALCANCES)}
              value={golpe.alcance}
              onChange={(e) => cambia({ alcance: e.target.value as Datos['alcance'] })}
            />
          </div>
          <div className="tercios">
            {elemento(0, 'Primer elemento')}
            {elemento(1, 'Segundo elemento')}
            <Selector
              etiqueta="Forma"
              vacio="Ninguna"
              opciones={Object.entries(FORMAS)}
              value={golpe.forma}
              onChange={(e) => cambia({ forma: e.target.value })}
            />
          </div>
          <PorElemento
            por={golpe.por ?? 1}
            cambia={(por) => cambia({ por })}
            textos={['Normal', 'Te hace el doble, ×2', 'Te hace la mitad, ½']}
          />
        </Columna>
        <ol className="pasos" aria-label="La cuenta, paso a paso">
          {pasos.map((p, i) => (
            <Paso
              key={`${p.titulo} ${i}`}
              baja
              titulo={p.titulo}
              detalle={p.detalle}
              cambio={`${numero(-p.n)} %`}
              antes={i ? pasos[i - 1].queda : golpe.cuanto}
              queda={p.queda}
              tope={Math.max(golpe.cuanto, ...pasos.map((x) => x.queda))}
            />
          ))}
        </ol>
      </div>
    </div>
  )
}
