import { todosLosLibres } from '../lib/hoja/fits.ts'
import { puntosDeStat } from '../lib/hoja/niveles.ts'
import { puntosRepartidos, secundarias, total } from '../lib/hoja/stats.ts'
import { NOMBRES, SIGLAS, type Hoja, type Sigla } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { Fila } from '../piezas/Caja.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import './Placa.css'
type PropsStat = { sigla: Sigla; valor: string; abajo: string; sube?: boolean }
export function Stat({ sigla, valor, abajo, sube }: PropsStat) {
  const apagado = valor === '0' || valor === '—'
  return (
    <div className="stat">
      <Fila g={8} alinea="baseline">
        <span className="t-subtitulo laton">{sigla}</span>
        <span className="t-dato suave">{NOMBRES[sigla]}</span>
      </Fila>
      <Fila reparte="space-between" alinea="baseline">
        <span className={apagado ? 't-numero suave' : 't-numero'}>{valor}</span>
        <span className={sube ? 't-dato-fuerte c-runa' : 't-dato suave'}>{abajo}</span>
      </Fila>
    </div>
  )
}
export function Placa({ hoja }: { hoja: Hoja }) {
  const vacia = !Object.keys(hoja.stats).length
  const libres = todosLosLibres(hoja)
  const puntos = vacia ? 0 : puntosDeStat(hoja.nivel) - puntosRepartidos(hoja.stats)
  return (
    <section className="placa f-superficie" aria-label="Estadísticas">
      <div className="placa-stats">
        {SIGLAS.map((s) => (
          <Stat
            key={s}
            sigla={s}
            valor={vacia ? '—' : numero(total(hoja, s))}
            abajo={`base ${vacia ? '—' : (hoja.stats[s]?.base ?? 0)}`}
          />
        ))}
      </div>
      <div className="placa-resumen">
        {Object.entries(secundarias(hoja)).map(([nombre, n]) => (
          <span key={nombre}>
            {nombre}{' '}
            <b>{vacia ? '—' : numero(n) + (nombre === 'Crítico' ? ' %' : '')}</b>
          </span>
        ))}
        <Fila g={8} style={{ marginLeft: 'auto' }}>
          <Rombo lado={20} color="var(--fondo-liso)" borde="var(--laton)" />
          <span>
            Puntos de fit <b>{libres}</b>
          </span>
        </Fila>
        <span>
          Puntos de stat <b>{numero(puntos)}</b> sin repartir
        </span>
      </div>
    </section>
  )
}
