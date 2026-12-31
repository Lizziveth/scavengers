import type { ReactNode } from 'react'
import { fechaEnTitulo } from '../lib/fecha.ts'
import { aSecciones } from '../lib/cronica/secciones.ts'
import type { Entrada } from '../lib/cronica/tipos.ts'
import { Columna } from '../piezas/Caja.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { BloqueDeCambio } from './Cambio.tsx'
export type Escrita = Pick<
  Entrada,
  'version' | 'titulo' | 'categoria' | 'fecha' | 'cambios'
>
type Props = {
  entrada: Escrita
  /** En el panel va más estrecha y con el título más pequeño */
  pequena?: boolean
  /** El enlace a los cambios completos */
  children?: ReactNode
}
export function EntradaGrande({ entrada: e, pequena, children }: Props) {
  return (
    <article className={pequena ? 'entrada-grande pequena' : 'entrada-grande'}>
      <Columna g={8} alinea="flex-start" className="version-y-fecha">
        <span className="t-numero">{e.version || '[versión]'}</span>
        <span className="t-dato suave">{fechaEnTitulo(e.fecha)}</span>
        <Badge tono="acento">Más reciente</Badge>
      </Columna>
      <Columna g={24} llena>
        <Columna g={8}>
          <h2 className={pequena ? 't-subtitulo' : 't-titulo-medio'}>
            {e.titulo || '[título]'}
          </h2>
          <span className="t-dato suave">{e.categoria ?? '[categoría]'}</span>
        </Columna>
        {aSecciones(e.cambios).map((s, i) => (
          <Columna key={i} g={8}>
            {s.nombre && <h3 className="t-boton">{s.nombre}</h3>}
            {s.cambios.map((c, n) => (
              <BloqueDeCambio key={n} {...c} />
            ))}
          </Columna>
        ))}
        {!e.cambios.length && <p className="suave">[cambios]</p>}
        {children}
      </Columna>
    </article>
  )
}
