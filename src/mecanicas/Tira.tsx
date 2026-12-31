import { Link } from 'react-router'
import type { Arbol } from '../lib/mecanicas/arbol.ts'
import type { OrigenEntero } from '../lib/mecanicas/tipos.ts'
import { Rombo } from '../piezas/Rombo.tsx'
import './Arbol.css'
import './Tira.css'
type Paso = { nivel: string; nombre: string; texto: string; slug?: string }
function pasos(clase: OrigenEntero, arbol: Arbol): Paso[] {
  const evoluciones = arbol.nodos.map((n) => n.rama as OrigenEntero)
  const primero = {
    nivel: 'Base',
    nombre: clase.nombre,
    texto: clase.ficha.nota ?? '[cómo se obtiene]',
  }
  if (!evoluciones.length) {
    const falta = (n: number) => ({
      nivel: '[nivel]',
      nombre: `[evolución ${n}]`,
      texto: '[requisito]',
    })
    return [primero, falta(1), falta(2)]
  }
  return [
    primero,
    ...evoluciones.map((e) => ({
      nivel: `Nivel ${e.nivel}`,
      nombre: e.nombre ?? '???',
      texto: e.ficha?.requisitos?.join(', ') || '[requisito]',
      slug: e.slug,
    })),
  ]
}
/** Las evoluciones de una clase hecha por un jugador: un remiendo con costura */
export function Tira({ clase, arbol }: { clase: OrigenEntero; arbol: Arbol }) {
  return (
    <section>
      <h2 className="margen t-titulo-medio" style={{ paddingBlock: '56px 24px' }}>
        Evoluciones
      </h2>
      <div className="remiendo f-superficie">
        <ol className="margen">
          {pasos(clase, arbol).map((p, i, todos) => (
            <li key={p.nombre}>
              <span className="t-subtitulo laton">{p.nivel}</span>
              <div className={i ? 'linea-de-tira' : 'linea-de-tira encendido'}>
                {p.slug ? (
                  <Link className="nodo" to={`/mecanicas/clases/${p.slug}`}>
                    <Rombo color="currentColor" />
                    {p.nombre}
                  </Link>
                ) : (
                  <span className="nodo">
                    <Rombo color="currentColor" />
                    {p.nombre}
                  </span>
                )}
                {i < todos.length - 1 && <i />}
              </div>
              <span className="suave">{p.texto}</span>
            </li>
          ))}
        </ol>
      </div>
    </section>
  )
}
