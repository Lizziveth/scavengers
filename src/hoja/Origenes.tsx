import type { ReactNode } from 'react'
import { Link } from 'react-router'
import { caminosDeClase } from '../lib/hoja/evolucion.ts'
import { camino, nombresDelCamino } from '../lib/hoja/familias.ts'
import { paraSubir } from '../lib/hoja/niveles.ts'
import { esElementalista } from '../lib/hoja/elementalista.ts'
import { useOrigenes, useSusHabilidades } from '../lib/hoja/pedir.ts'
import type { Hoja, Origen } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { Pista } from '../piezas/Barra.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
type Suyo = Hoja['origenes'][number]
export type TipoDeOrigen = Origen['tipo']
type Props = {
  hoja: Hoja
  anade?: (tipo: TipoDeOrigen) => void
  cambia?: (suyo: Suyo) => void
}
const RUTA = { clase: 'clases', raza: 'razas', poder: 'razas' }
const GRUPOS = [
  ['clase', 'Clases'],
  ['raza', 'Razas'],
  ['poder', 'Otros poderes'],
] as const
function Tarjeta({ suyo, hoja, cambia }: { suyo: Suyo; hoja: Hoja } & Props) {
  const { data: todos = [] } = useOrigenes()
  const { origen, nivel, experiencia } = suyo
  const porElementos = esElementalista(camino(origen, todos))
  const { data: suyas } = useSusHabilidades(hoja, porElementos)
  const cuantas = (porElementos ? (suyas ?? []) : hoja.habilidades).filter(
    (h) => h.origen_id === origen.id,
  ).length
  const hace = paraSubir(nivel)
  const poder = origen.tipo === 'poder'
  const caminos = caminosDeClase(hoja, todos)
  const principal = caminos.length > 1 && caminos[0].at(-1)?.id === origen.id
  const conCamino = camino(origen, todos).length > 1
  const debajo = conCamino
    ? nombresDelCamino(origen, todos)
    : (hoja.ajustes.notas?.[origen.slug] ?? `${cuantas} habilidades`)
  const dentro: ReactNode = poder ? (
    <>
      <span className="t-boton">{origen.nombre}</span>
      <span className="t-dato suave">{debajo}</span>
    </>
  ) : (
    <>
      <Fila reparte="space-between" alinea="baseline">
        <span className="t-subtitulo">{origen.nombre}</span>
        <b className="t-dato-fuerte">Nivel {nivel}</b>
      </Fila>
      <span className="t-dato suave">{debajo}</span>
      {principal && <span className="t-dato">Clase principal</span>}
      <Columna g={4} style={{ paddingTop: 8 }}>
        <Pista tipo="xp" nombre="Experiencia" ahora={experiencia} max={hace} />
        <span className="t-dato suave">
          Faltan {numero(hace - experiencia)} para el {nivel + 1}
        </span>
      </Columna>
    </>
  )
  return cambia ? (
    <button type="button" className="tarjeta-origen" onClick={() => cambia(suyo)}>
      {dentro}
    </button>
  ) : (
    <Link
      className="tarjeta-origen"
      to={`/mecanicas/${RUTA[origen.tipo]}/${origen.slug}`}
    >
      {dentro}
    </Link>
  )
}
export function Origenes(p: Props) {
  return (
    <Columna g={p.hoja.origenes.length ? 24 : 16}>
      <h2 className="t-subtitulo">Clases y razas</h2>
      {GRUPOS.map(([tipo, titulo]) => {
        const suyos = p.hoja.origenes.filter((o) => o.origen.tipo === tipo)
        const tarjetas = suyos.map((s) => <Tarjeta key={s.origen.id} suyo={s} {...p} />)
        return (
          <Columna key={tipo} g={8} className={suyos.length ? '' : 'apartado-corto'}>
            <Fila reparte="space-between" style={{ minHeight: 32 }}>
              <h3 className="t-dato suave">{titulo}</h3>
              {p.anade && <Accion onClick={() => p.anade?.(tipo)}>+ Añadir</Accion>}
            </Fila>
            {tipo !== 'poder' && tarjetas}
            {tipo === 'poder' && tarjetas.length > 0 && (
              <div className="poderes">{tarjetas}</div>
            )}
          </Columna>
        )
      })}
    </Columna>
  )
}
