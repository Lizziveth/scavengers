import { useState } from 'react'
import { useSWRConfig } from 'swr'
import { useAvisar } from '../lib/avisos.ts'
import {
  guardaTramos,
  ordenados,
  useTramosDeDado,
  type Tramo,
} from '../lib/calculadora/dadosPorNivel.ts'
import { numero } from '../lib/numeros.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { CampoNumero } from '../piezas/Numero.tsx'
/** Lo que vale cada punto de un dado, según el nivel. Cambia en todas las hojas */
export function DadosPorNivel() {
  const { data } = useTramosDeDado()
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const [suyos, setSuyos] = useState<Tramo[] | null>(null)
  const [guardando, setGuardando] = useState(false)
  const tramos = suyos ?? data
  if (!tramos) return null
  const pon = (cual: number, cambios: Partial<Tramo>) =>
    setSuyos(tramos.map((t, i) => (i === cual ? { ...t, ...cambios } : t)))
  const repetido = new Set(tramos.map((t) => t.desde)).size < tramos.length
  const mal = repetido || tramos.some((t) => t.desde < 1 || t.por <= 0)
  async function guarda() {
    if (!tramos || mal) {
      const texto = repetido
        ? 'Hay dos líneas con el mismo nivel'
        : 'Ni el nivel ni el multiplicador pueden ser 0'
      return avisar({ tipo: 'mal', texto })
    }
    setGuardando(true)
    const bien = await guardaTramos(tramos)
    if (bien) {
      await mutate('tramos-de-dado')
      setSuyos(null)
    }
    setGuardando(false)
    avisar(
      bien
        ? { tipo: 'bien', texto: 'Dados guardados. Ya cuentan en todas las hojas' }
        : { tipo: 'mal', texto: 'No se han guardado los dados' },
    )
  }
  const orden = ordenados(tramos)
  const hasta = (t: Tramo) => {
    const siguiente = orden.find((x) => x.desde > t.desde)
    return siguiente ? `hasta el ${numero(siguiente.desde - 1)}` : 'en adelante'
  }
  return (
    <Columna g={16}>
      <h2 className="t-titulo-medio">Multiplicador de dados</h2>
      <p className="suave">
        Lo que vale cada punto de un dado, según el nivel del personaje. Al guardar,
        cambia en todas las hojas.
      </p>
      {tramos.map((t, i) => (
        <Fila key={i} g={16} alinea="flex-end" style={{ flexWrap: 'wrap' }}>
          <div style={{ width: 128 }}>
            <CampoNumero
              etiqueta="Desde el nivel"
              valor={t.desde}
              cambia={(desde) => pon(i, { desde })}
            />
          </div>
          <div style={{ width: 128 }}>
            <CampoNumero
              etiqueta="Multiplica por"
              valor={t.por}
              cambia={(por) => pon(i, { por })}
            />
          </div>
          <Fila g={16} style={{ height: 48 }}>
            <span className="t-dato suave">{hasta(t)}</span>
            {tramos.length > 1 && (
              <Accion
                aria-label={`Quitar el tramo desde el nivel ${t.desde}`}
                onClick={() => setSuyos(tramos.filter((_, m) => m !== i))}
              >
                Quitar
              </Accion>
            )}
          </Fila>
        </Fila>
      ))}
      <Fila g={16}>
        <Accion
          onClick={() => {
            const ultimo = orden[orden.length - 1]
            const nuevo = { desde: ultimo.desde + 50, por: ultimo.por * 10 }
            setSuyos([...tramos, nuevo])
          }}
        >
          + Añadir tramo
        </Accion>
        {suyos && (
          <>
            <Boton onClick={() => setSuyos(null)}>Cancelar</Boton>
            <Boton tipo="primario" disabled={guardando} onClick={guarda}>
              Guardar dados
            </Boton>
          </>
        )}
      </Fila>
    </Columna>
  )
}
