import { useLocation } from 'react-router'
import { useEffect } from 'react'
import { FUSIONABLES, FUSIONES, nombreDeElemento } from '../lib/elementos.ts'
import type { Pagina } from '../lib/mecanicas/tipos.ts'
import { useNota } from '../lib/notas.ts'
import { useQuien } from '../lib/quien.ts'
import { Fila } from '../piezas/Caja.tsx'
import { Elemento } from '../piezas/Elemento.tsx'
import { EnlaceRosa } from '../piezas/Enlace.tsx'
import { Filtro } from '../piezas/Filtro.tsx'
import { Texto } from '../piezas/Texto.tsx'
import './Fusiones.css'
import { FusionQueSeUsa } from './QuienLoUsa.tsx'
/** Las 42, con los dos elementos de los que sale cada una */
export function Fusiones({ paginas }: { paginas: Pagina[] }) {
  const { esGM } = useQuien()
  const { pathname, search, hash } = useLocation()
  const [con, eligeCon] = useNota('con')
  const lista = con ? FUSIONES.filter((f) => f.de.includes(con)) : FUSIONES
  useEffect(() => {
    if (hash) document.getElementById(hash.slice(1))?.scrollIntoView()
    // Y otra vez al llegar los textos, que la bajan
  }, [hash, search, paginas.length])
  return (
    <section className="fusiones">
      <Fila g={16} alinea="baseline">
        <h2 className="t-titulo-medio">Fusiones</h2>
        <span className="suave">{lista.length}</span>
      </Fila>
      <Fila g={8} role="group" aria-label="De qué elemento" className="de-que">
        <Filtro activo={!con} alPulsar={() => eligeCon('')}>
          Todas
        </Filtro>
        {FUSIONABLES.map((e) => (
          <Filtro key={e} activo={con === e} alPulsar={() => eligeCon(e)}>
            <Elemento clave={e} lado={24} />
            {nombreDeElemento(e)}
          </Filtro>
        ))}
      </Fila>
      <ul>
        {lista.map((f) => {
          const p = paginas.find((x) => x.slug === `fusion-${f.clave}`)
          return (
            <li key={f.clave} id={f.clave}>
              <Elemento clave={f.clave} lado={112} />
              <div>
                <Fila reparte="space-between" g={16}>
                  <h3 className="t-subtitulo">{f.nombre}</h3>
                  {esGM && p && (
                    <EnlaceRosa
                      to={`/panel/mecanicas?editar=paginas-${p.id}`}
                      state={{ desde: `${pathname}${search}#${f.clave}` }}
                    >
                      Editar
                    </EnlaceRosa>
                  )}
                </Fila>
                <p className="formula t-dato">
                  {f.de.map((e, i) => (
                    <span key={e}>
                      {i > 0 && '+ '}
                      <Elemento clave={e} lado={24} />
                      {nombreDeElemento(e)}
                    </span>
                  ))}
                </p>
                <p className={p?.contenido ? '' : 'suave'}>
                  <Texto>{p?.contenido || '[descripción]'}</Texto>
                </p>
                <FusionQueSeUsa clave={f.clave} nombre={f.nombre} />
              </div>
            </li>
          )
        })}
      </ul>
    </section>
  )
}
