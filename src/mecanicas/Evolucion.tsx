import { Link } from 'react-router'
import { GODLIKE, haceArbol, NIVELES, type Rama } from '../lib/mecanicas/arbol.ts'
import { listaDeBonos } from '../lib/mecanicas/bonos.ts'
import { baseDe } from '../lib/mecanicas/origenes.ts'
import { usePonImagen } from '../lib/mecanicas/ponImagen.ts'
import type { FichaDeOrigen, OrigenEntero } from '../lib/mecanicas/tipos.ts'
import { conSigno } from '../lib/numeros.ts'
import { Escenario } from '../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Dato } from '../piezas/Dato.tsx'
import { Vuelta } from '../piezas/Enlace.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
import { Rombo } from '../piezas/Rombo.tsx'
import { Clave } from '../piezas/Texto.tsx'
import { DeSuClase } from './DeSuClase.tsx'
import './Evolucion.css'
import { Imagen } from './Imagen.tsx'
/** El alto de cada peldaño: base, 30, 60, 100, 150 y Godlike */
const ALTOS = [196, 244, 292, 356, 404, 468]
const escalon = (nivel: number) =>
  nivel >= GODLIKE ? 5 : NIVELES.findLastIndex((n) => nivel >= n) + 1
type Props = {
  clase: OrigenEntero
  clases: OrigenEntero[]
  ramas: Rama[]
  piden: Record<string, string[]>
}
/** De la base a la última. Después de la actual sigue solo si no hay que elegir */
function camino({ clase, clases, ramas }: Props) {
  const base = baseDe(clase, clases)
  const { godlike } = haceArbol(base, ramas)
  const pasos = [clase]
  while (pasos[0].id !== base.id) {
    const madre = clases.find((c) => c.id === pasos[0].padre_id)
    if (!madre) break
    pasos.unshift(madre)
  }
  for (;;) {
    const ultima = pasos[pasos.length - 1]
    const hijas = clases.filter(
      (c) => c.padre_id === ultima.id && c.nivel > ultima.nivel && c.nivel < GODLIKE,
    )
    if (hijas.length !== 1 || ultima.id === base.id) break
    pasos.push(hijas[0])
  }
  const final = clases.find((c) => c.id === godlike?.id)
  return { base, pasos: final && final !== clase ? [...pasos, final] : pasos }
}
type PropsPeldano = { paso: OrigenEntero; actual: boolean; n: number }
function Peldano({ paso, actual, n }: PropsPeldano) {
  const ponImagen = usePonImagen('origenes')
  const nivel = n === 5 ? 'Godlike' : paso.nivel ? `Nivel ${paso.nivel}` : 'Base'
  return (
    <li
      className={`peldano ${actual ? 'actual' : ''} ${n === 5 ? 'final' : ''}`}
      style={{ gridColumn: n + 1, height: ALTOS[n] }}
    >
      <Imagen
        imagen={paso.imagen}
        estilo={{ width: actual ? 177 : 176, flex: 1 }}
        sube={ponImagen?.(paso.id)}
      />
      <Link
        to={`/mecanicas/clases/${paso.slug}`}
        aria-current={actual ? 'page' : undefined}
      >
        <b className="t-boton">{paso.nombre}</b>
        <span className="t-dato suave">{nivel}</span>
      </Link>
    </li>
  )
}
/** En qué escalón va cada uno. Nunca dos en el mismo: 90 tras 70 sube uno más */
function escalones(pasos: OrigenEntero[]) {
  let ultimo = -1
  return pasos.map((p, i) => {
    const suyo = p.expandida && p.nivel < GODLIKE ? i : escalon(p.nivel)
    ultimo = suyo === 5 ? 5 : Math.min(4, Math.max(suyo, ultimo + 1))
    return ultimo
  })
}
function Requisitos({ clase, piden }: Pick<Props, 'clase' | 'piden'>) {
  const comunes = piden[clase.nivel] ?? []
  const suyos = clase.ficha.requisitos ?? ['[requisitos]']
  return (
    <Columna g={16} className="requisitos">
      <h2 className="t-subtitulo">Requisitos</h2>
      <ul>
        {suyos.map((requisito) => (
          <li key={requisito}>
            <Rombo />
            {requisito}
          </li>
        ))}
      </ul>
      {comunes.length > 0 && (
        <p className="suave">
          Además, los requisitos comunes de nivel {clase.nivel}:{' '}
          {comunes.map((nombre, i) => (
            <span key={nombre}>
              {i > 0 && ' y '}
              <Clave nombre={nombre} />
            </span>
          ))}
          .
        </p>
      )}
    </Columna>
  )
}
const COLORES: Record<string, string> = { HP: 'var(--dano)', SP: 'var(--utilidad)' }
const signo = (n: unknown) => (typeof n === 'number' ? conSigno(n) : '+[n.º]')
function AlEvolucionar({ ficha }: { ficha: FichaDeOrigen }) {
  const bonos = listaDeBonos(ficha.bonos ?? { HP: '', SP: '' })
  return (
    <Columna g={16} llena>
      <h2 className="t-subtitulo">Al evolucionar</h2>
      <div className="bonos-al-evolucionar">
        {bonos.map(([sigla, n]) => (
          <div key={sigla}>
            <span
              className="t-boton"
              style={{ color: COLORES[sigla] ?? 'var(--laton)' }}
            >
              {sigla}
            </span>
            <span className="t-numero-fila">{signo(n)}</span>
          </div>
        ))}
      </div>
      <Columna g={8} className="por-nivel">
        <Dato nombre="Vida por nivel">
          <b className="t-boton">{signo(ficha.porNivel?.HP)} HP</b>
        </Dato>
        <Dato nombre="SP por nivel">
          <b className="t-boton">{signo(ficha.porNivel?.SP)} SP</b>
        </Dato>
      </Columna>
    </Columna>
  )
}
export function Evolucion(p: Props) {
  const { clase: c, piden } = p
  const { base, pasos } = camino(p)
  const suben = escalones(pasos)
  const ultima = c.nivel >= GODLIKE
  return (
    <>
      <title>{`${c.nombre}, Scavengers`}</title>
      <Escenario alto={680} />
      <div className="margen cabecera-de-evolucion">
        <Columna g={16} alinea="flex-start">
          <Vuelta
            a={`/mecanicas/clases/${base.slug}?elegida=${c.slug}`}
            edita={`origenes-${c.id}`}
          >
            {base.nombre}
          </Vuelta>
          <h1 className="t-nombre">{c.nombre}</h1>
          <Fila g={8}>
            {piden[c.nivel]?.includes('Renacido') && (
              <Badge tono="laton">Renacido</Badge>
            )}
            {ultima ? (
              <Badge tono="godlike">Godlike</Badge>
            ) : (
              <Badge tono="laton">Nivel {c.nivel}</Badge>
            )}
            {c.oculta && <Badge>Secreta</Badge>}
          </Fila>
        </Columna>
        <ol className="camino">
          {pasos.map((paso, i) => (
            <Peldano key={paso.id} paso={paso} actual={paso.id === c.id} n={suben[i]} />
          ))}
        </ol>
      </div>
      <Columna g={72} className="margen" style={{ paddingTop: 72 }}>
        {c.descripcion && <Prosa>{c.descripcion}</Prosa>}
        <div className="requisitos-y-bonos">
          <Requisitos clase={c} piden={piden} />
          <AlEvolucionar ficha={c.ficha} />
        </div>
        <DeSuClase key={c.id} id={c.id} nombre={c.nombre} />
      </Columna>
    </>
  )
}
