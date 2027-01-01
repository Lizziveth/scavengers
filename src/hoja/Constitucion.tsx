import type { Borrador } from '../lib/hoja/borrador.ts'
import { vidaDeCNS, type Tramos } from '../lib/hoja/constitucion.ts'
import { total } from '../lib/hoja/stats.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { Grupo } from '../piezas/Grupo.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { CampoNumero } from '../piezas/Numero.tsx'
const TRAMOS = ['Hasta el nivel 30', 'Del 31 al 60', 'Del 61 al 89', 'Desde el 90']
const A_MANO = 'Poner a mano la Vida que da la Constitución'
type Props = {
  hoja: Hoja
  cambia: (cambios: Borrador) => void
  /** Se han colocado a mano los puntos de cada tramo */
  coloca: (tramos: Tramos) => void
}
/** Cuánta Vida dan los puntos de CNS y cuánto SP da la INT */
export function Constitucion({ hoja, cambia, coloca }: Props) {
  const c = vidaDeCNS(hoja)
  const aMano = !!hoja.ajustes.constitucionAMano
  const inteligencia = total(hoja, 'INT')
  const sp = hoja.recursos.sp?.nombre ?? 'SP'
  return (
    <Grupo
      titulo="CNS e INT"
      nota="Lo que dan de Vida y SP"
      recuento={`+${numero(c.total)} de Vida, +${numero(inteligencia)} de ${sp}`}
    >
      <Columna g={16} style={{ padding: '16px 0' }}>
        {!aMano && (
          <>
            <p className="suave">
              Cada punto de CNS da más Vida cuanto más alto es el nivel en que se puso.
              Los nuevos van solos al tramo de tu nivel. Si los pusiste antes, colócalos
              aquí.
            </p>
            <div className="rejilla-de-ajustes">
              {TRAMOS.map((texto, i) => (
                <CampoNumero
                  key={texto}
                  etiqueta={texto}
                  valor={c.tramos[i]}
                  cambia={(n) =>
                    coloca(
                      c.tramos.map((x, j) =>
                        j === i ? Math.max(0, Math.round(n)) : x,
                      ) as Tramos,
                    )
                  }
                />
              ))}
            </div>
            {c.faltan !== 0 && (
              <p className="error">
                {c.faltan > 0
                  ? `Te quedan ${numero(c.faltan)} puntos de CNS por colocar.`
                  : `Has colocado ${numero(-c.faltan)} puntos de CNS de más.`}
              </p>
            )}
            {c.avisos.map((a) => (
              <p key={a} className="error">
                {a}
              </p>
            ))}
            <Columna g={8}>
              {TRAMOS.map(
                (texto, i) =>
                  c.tramos[i] > 0 && (
                    <Dato key={texto} nombre={texto}>
                      {numero(c.tramos[i])} × {numero(c.vale[i])} = {numero(c.da[i])}
                    </Dato>
                  ),
              )}
              {c.extra > 0 && (
                <Dato nombre="Después de 700 puntos">
                  {numero(c.extra)} × 2.000 = {numero(c.deExtra)}
                </Dato>
              )}
              <Dato nombre={`${sp}, el total de INT`}>{numero(inteligencia)}</Dato>
            </Columna>
          </>
        )}
        <Fila g={16} reparte="space-between" style={{ minHeight: 40 }}>
          <span>{A_MANO}, en Vida, extra</span>
          <Interruptor
            nombre={A_MANO}
            encendido={aMano}
            cambia={(si) => cambia({ ajustes: { constitucionAMano: si } })}
          />
        </Fila>
      </Columna>
    </Grupo>
  )
}
