import { Fragment, useEffect, useState } from 'react'
import { useLocation } from 'react-router'
import type { Nivel, Pagina } from '../../lib/mecanicas/tipos.ts'
import { usePaginas } from '../../lib/mecanicas/pedir.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { TablaDeExperiencia } from '../../mecanicas/TablaDeExperiencia.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { EnlaceLateral } from '../../piezas/Habilidad.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import './Reglas.css'
/** La del ejemplo: su último nivel es el total */
function Suma({ partes }: { partes: Nivel[] }) {
  const total = partes.at(-1)
  return (
    <div className="placa suma f-superficie">
      <span className="t-titulo-medio laton">{total?.nombre}</span>
      {partes.map((p, i) => (
        <Fragment key={p.nombre}>
          {i > 0 && (
            <span className="t-titulo-medio suave">{p === total ? '=' : '+'}</span>
          )}
          <div>
            <b className="t-numero-pieza">{p.valor}</b>
            <span className="suave">{p === total ? 'Total' : p.nombre}</span>
          </div>
        </Fragment>
      ))}
    </div>
  )
}
function Niveles({ niveles }: { niveles: Nivel[] }) {
  return (
    <dl className="niveles-de-clase">
      {niveles.map((n) => (
        <div key={n.nombre}>
          <dt className={`t-subtitulo ${/^\d/.test(n.nombre ?? '') ? '' : 'godlike'}`}>
            {n.nombre}
          </dt>
          <dd>{n.texto}</dd>
        </div>
      ))}
    </dl>
  )
}
/** Cuál de los apartados se está leyendo */
function useApartado(reglas: Pagina[]) {
  const { hash } = useLocation()
  const [visto, setVisto] = useState('')
  useEffect(() => {
    if (hash) document.getElementById(hash.slice(1))?.scrollIntoView()
    const mira = new IntersectionObserver(
      (cambios) => {
        const entra = cambios.find((c) => c.isIntersecting)
        if (entra) setVisto(entra.target.id)
      },
      { rootMargin: '-20% 0px -70% 0px' },
    )
    for (const r of reglas) {
      const este = document.getElementById(r.slug)
      if (este) mira.observe(este)
    }
    return () => mira.disconnect()
  }, [hash, reglas])
  return visto || reglas[0]?.slug
}
const NINGUNA: Pagina[] = []
export default function Reglas() {
  const { data: reglas = NINGUNA, error, mutate, isLoading } = usePaginas('regla')
  const actual = useApartado(reglas)
  const suma = reglas.find((r) => r.slug === 'estadisticas')?.niveles ?? []
  return (
    <>
      <Cabecera alto={392}>
        <TituloDePagina titulo="Reglas" />
      </Cabecera>
      <div className="margen">
        {suma.length > 0 && <Suma partes={suma} />}
        <div className="cuerpo-de-reglas">
          <nav aria-label="En esta página">
            <h2 className="t-dato suave">En esta página</h2>
            {reglas.map((r) => (
              <EnlaceLateral
                key={r.id}
                a={`#${r.slug}`}
                texto={r.nombre}
                activo={r.slug === actual}
              />
            ))}
          </nav>
          <Columna g={56}>
            {error && <NoCarga que="las reglas" reintenta={() => mutate()} />}
            {isLoading && <Cargando filas={6} />}
            {reglas.map((r) => (
              <section key={r.id} id={r.slug} className="regla">
                <h2 className="t-titulo-medio">{r.nombre}</h2>
                {r.contenido && <Prosa>{r.contenido}</Prosa>}
                {r.niveles.length > 0 && r.niveles !== suma && (
                  <Niveles niveles={r.niveles} />
                )}
                {r.slug === 'experiencia' && <TablaDeExperiencia />}
              </section>
            ))}
          </Columna>
        </div>
      </div>
    </>
  )
}
