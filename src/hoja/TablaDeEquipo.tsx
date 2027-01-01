import { susConjuntos } from '../lib/hoja/conjuntos.ts'
import { BONOS, nombreDe, PUESTOS } from '../lib/hoja/equipo.ts'
import type { Hoja, Objeto } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import './TablaDeEquipo.css'
type Props = { hoja: Hoja; edita?: (o: Objeto) => void }
function Celda({
  valor,
  fuerte,
}: {
  valor?: number | string | boolean
  fuerte?: boolean
}) {
  if (!valor && !fuerte) return <td />
  const texto = typeof valor === 'number' ? numero(valor) : String(valor)
  return <td className={texto.startsWith('−') ? 'resta' : ''}>{texto}</td>
}
/** La suma de una columna. Si solo hay porcentajes, los enseña */
function suma(piezas: Pick<Objeto, 'bonos'>[], clave: string) {
  const valores = piezas.map((o) => o.bonos[clave])
  const numeros = valores.filter((v) => typeof v === 'number')
  const textos = valores.filter((v) => typeof v === 'string')
  if (!numeros.length && textos.length) return textos.join(', ')
  return numeros.reduce((a, b) => a + b, 0)
}
export function TablaDeEquipo({ hoja, edita }: Props) {
  const piezas = PUESTOS.flatMap(
    (p) => hoja.objetos.find((o) => o.equipado && o.puesto === p) ?? [],
  )
  const sets = susConjuntos(hoja).filter((c) => c.completo)
  const sp = hoja.recursos.sp?.nombre ?? 'SP'
  return (
    <div className="desplaza" role="region" aria-label="Lo que suma" tabIndex={0}>
      <table className="tabla-equipo">
        <thead>
          <tr>
            <th scope="col">Pieza</th>
            {BONOS.map((b) => (
              <th key={b} scope="col">
                {b === 'SP' ? sp : b}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {piezas.map((o) => (
            <tr key={o.id}>
              <th scope="row">
                {edita ? (
                  <button type="button" onClick={() => edita(o)}>
                    {nombreDe(o)}
                  </button>
                ) : (
                  nombreDe(o)
                )}
              </th>
              {BONOS.map((b) => (
                <Celda key={b} valor={o.bonos[b]} />
              ))}
            </tr>
          ))}
          {sets.map((c) => (
            <tr key={c.nombre}>
              <th scope="row">{c.nombre}</th>
              {BONOS.map((b) => (
                <Celda key={b} valor={c.bonos[b]} />
              ))}
            </tr>
          ))}
        </tbody>
        <tfoot>
          <tr>
            <th scope="row">Total del equipo</th>
            {BONOS.map((b) => (
              <Celda key={b} valor={suma([...piezas, ...sets], b)} fuerte />
            ))}
          </tr>
        </tfoot>
      </table>
    </div>
  )
}
