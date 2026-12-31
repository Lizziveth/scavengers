import { useDeferredValue, useState } from 'react'
import { coincide } from '../../lib/buscar.ts'
import {
  sinError,
  type Calculadora,
  type Fila as Una,
} from '../../lib/calculadora/useCalculadora.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { numero } from '../../lib/numeros.ts'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Grupo } from '../../piezas/Grupo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
type Props = { c: Calculadora; anade?: () => void }
const cuantas = (n: number) => `${n} ${n === 1 ? 'habilidad' : 'habilidades'}`
export function TablaDeHabilidades({ c, anade }: Props) {
  const { filas, elegida } = c
  const { data: origenes = [] } = useOrigenes()
  const [texto, setTexto] = useState('')
  const [origen, setOrigen] = useState('')
  const buscado = useDeferredValue(texto.trim())
  const suyos = [...new Set(filas.map((x) => x.origen))].map(
    (slug) =>
      [
        slug || 'propias',
        origenes.find((o) => o.slug === slug)?.nombre ?? 'Personalizadas',
      ] as const,
  )
  const vistas = filas.filter(
    ({ habilidad: h, origen: suyo }) =>
      (!origen || (suyo || 'propias') === origen) &&
      (!buscado || coincide(buscado, h.nombre, h.formula, h.efecto)),
  )
  const grupos = [...new Set(vistas.map((x) => x.grupo))].map(
    (nombre) => [nombre, vistas.filter((x) => x.grupo === nombre)] as const,
  )
  const filtrado = !!buscado || !!origen
  return (
    <Columna g={16} llena>
      <Fila reparte="space-between">
        <Fila g={12} alinea="baseline">
          <h2 className="t-subtitulo" id="habilidades">
            Habilidades
          </h2>
          <span className="suave">{filas.length}</span>
        </Fila>
        {anade && (
          <Accion aria-label="Añadir habilidad" onClick={anade}>
            + Añadir
          </Accion>
        )}
      </Fila>
      <div className="buscar-habilidad">
        <Busqueda texto="Buscar habilidad" valor={texto} cambia={setTexto} />
        <Selector
          etiqueta="Origen"
          opciones={[['', 'Todos los orígenes'], ...suyos]}
          value={origen}
          onChange={(e) => setOrigen(e.target.value)}
        />
      </div>
      <div>
        <div className="fila-calculo titulos" aria-hidden="true">
          <span>Habilidad</span>
          <span>Fórmula</span>
          <span>Daño</span>
          <span>Crítico</span>
        </div>
        <Columna g={8}>
          {grupos.map(([nombre, lista], i) => (
            <Grupo
              // Al filtrar se abren todos. Al quitar el filtro, vuelven a su sitio
              key={`${nombre} ${filtrado}`}
              fino
              titulo={nombre}
              recuento={cuantas(lista.length)}
              abierto={filtrado || i < 2 || lista.some((x) => x === elegida)}
            >
              {lista.map((x) => (
                <Cuenta key={x.habilidad.id} c={c} x={x} />
              ))}
            </Grupo>
          ))}
        </Columna>
        {!vistas.length && <Vacio>Ninguna habilidad cumple esa búsqueda.</Vacio>}
      </div>
    </Columna>
  )
}
function Cuenta({ c, x }: { c: Calculadora; x: Una }) {
  const cuenta = c.cuenta(x)
  const { nombre, formula } = x.habilidad
  const cifra = (n: number | null) =>
    n === null ? <span className="suave">—</span> : <span>{numero(n)}</span>
  return (
    <button
      type="button"
      className="fila-calculo"
      aria-pressed={x === c.elegida}
      onClick={() => c.elige(x)}
    >
      <span>
        <span className="clave">{nombre}</span>
      </span>
      {sinError(cuenta) ? (
        <>
          <span className="t-dato">{formula}</span>
          {cifra(cuenta.normal)}
          {cifra(cuenta.critico)}
        </>
      ) : (
        <span className="t-dato no-sale">{cuenta.error}</span>
      )}
    </button>
  )
}
