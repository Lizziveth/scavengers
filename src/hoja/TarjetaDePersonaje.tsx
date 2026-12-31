import { Link } from 'react-router'
import { clasesDe, sinEmpezar, type EnLista } from '../lib/hoja/lista.ts'
import { maximo } from '../lib/hoja/stats.ts'
import { numero } from '../lib/numeros.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Retrato } from './Retrato.tsx'
export function TarjetaDePersonaje({ p }: { p: EnLista }) {
  const vacia = sinEmpezar(p)
  const sp = p.recursos.sp?.nombre ?? 'SP'
  const ahora = (que: 'vida' | 'sp') =>
    vacia ? `[${que === 'sp' ? 'SP' : que}]` : numero(p.recursos[que]?.ahora ?? 0)
  return (
    <Link to={`/personajes/${p.slug}`} className="tarjeta-personaje">
      <Retrato imagen={p.imagen} nombre="" ancho={296} alto={376} />
      {p.slug === 'alende' && p.imagen === 'retrato-alende' && (
        <img className="sobresale" src="/imagenes/sombrero-alende.webp" alt="" />
      )}
      <Columna g={4} style={{ paddingTop: 8 }}>
        <Fila reparte="space-between" alinea="baseline" g={8}>
          <h3 className="t-subtitulo">{p.nombre}</h3>
          <span className="t-dato" style={{ flex: 'none' }}>
            Nivel {vacia ? '[n.º]' : p.nivel}
          </span>
        </Fila>
        <p className="suave">{clasesDe(p)}</p>
        <div className="recursos t-dato">
          <Fila g={8}>
            <b className="t-dato-fuerte" style={{ color: 'var(--dano)' }}>
              Vida
            </b>
            {ahora('vida')}
          </Fila>
          <Fila g={8} title={`${numero(maximo(p, 'sp'))} como máximo`}>
            <b className="t-dato-fuerte" style={{ color: 'var(--utilidad)' }}>
              {sp}
            </b>
            {ahora('sp')}
          </Fila>
        </div>
      </Columna>
    </Link>
  )
}
