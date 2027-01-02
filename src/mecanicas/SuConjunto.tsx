import { Link } from 'react-router'
import { useConjuntos } from '../lib/hoja/conjuntos.ts'
import { bonosDe } from '../lib/mecanicas/objeto.ts'
import { useObjetosDeWiki } from '../lib/mecanicas/pedir.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Badge, Bono } from '../piezas/Etiqueta.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
/** Un set: cuántas piezas pide, qué da completo y cuáles son */
export function SuConjunto({ nombre }: { nombre: string }) {
  const { data: sets } = useConjuntos()
  const { data: objetos = [] } = useObjetosDeWiki()
  const c = sets?.find((x) => x.nombre === nombre)
  if (!c) return null
  const piezas = objetos.filter((o) => o.conjunto === nombre)
  const bonos = bonosDe(c)
  const total = piezas.length + c.cartas.length
  return (
    <Columna g={16}>
      <Fila g={16} alinea="baseline" style={{ flexWrap: 'wrap' }}>
        <h2 className="t-titulo-medio">{nombre}</h2>
        <span className="suave">
          {c.pide && c.pide < total
            ? `Con ${c.pide} de sus ${total} piezas puestas`
            : `Con sus ${total} piezas puestas`}
        </span>
      </Fila>
      {bonos.length > 0 && (
        <Fila g={8} style={{ flexWrap: 'wrap' }}>
          {bonos.map(([sigla, n]) => (
            <Bono key={sigla} nombre={sigla} valor={n} />
          ))}
        </Fila>
      )}
      <div className="suave">
        <Prosa>{c.efecto || `[qué da ${nombre}]`}</Prosa>
      </div>
      <Fila g={16} style={{ flexWrap: 'wrap' }}>
        {piezas.map((o) => (
          <Link key={o.id} className="accion" to={`/mecanicas/objetos/${o.slug}`}>
            {o.nombre}
          </Link>
        ))}
        {c.cartas.map((carta) => (
          <Badge key={carta}>{carta}</Badge>
        ))}
      </Fila>
    </Columna>
  )
}
