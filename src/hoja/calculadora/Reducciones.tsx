import { Fragment, type ReactNode } from 'react'
import { Link } from 'react-router'
import {
  ELEMENTOS,
  enPorciento,
  reduce,
  TOPE,
  type Fuente,
  type Recibido,
} from '../../lib/calculadora/defensa.ts'
import { cuanto } from '../../lib/calculadora/combate.ts'
import { conMayuscula } from '../../lib/formulas/probar.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { numero } from '../../lib/numeros.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import '../../piezas/FilaDeFit.css'
type Props = {
  c: Calculadora
  fuentes: Fuente[]
  recibido: Recibido
  /** Abre la ventana de las reducciones. Solo quien puede editar */
  edita?: () => void
}
/** Un nombre que lleva a su página de Mecánicas */
function Clave({ pagina, children }: { pagina: string; children: string }) {
  return (
    <Link
      className="en-linea"
      to={`/mecanicas/${pagina}?q=${encodeURIComponent(children)}`}
    >
      {children}
    </Link>
  )
}
export function Reducciones({ c, fuentes, recibido, edita }: Props) {
  const { combate, hoja } = c
  const { DEF, MDEF } = combate.valores
  const de = (cual: string) => reduce(fuentes, cual)
  const espiritu = hoja.ajustes.reducciones?.find(
    (r) => r.de === 'espiritual' && r.objeto,
  )
  const puntos =
    espiritu && fuentes.some((f) => f.nombre === espiritu.nombre)
      ? `, ${numero(espiritu.cantidad * 100)}`
      : ''
  const fila = (cual: string, nombre: string, detras = '') => {
    const n = de(cual)
    const valor = n < 0 ? `Recibe un ${numero(-n)} % más` : enPorciento(n)
    return (
      <Dato key={cual} nombre={nombre} cuenta={recibido.usadas.includes(cual)}>
        {n || !detras
          ? [valor, detras].filter(Boolean).join(', ')
          : conMayuscula(detras)}
      </Dato>
    )
  }
  const grupo = (titulo: string, filas: ReactNode) => (
    <Columna g={8}>
      <h3 className="t-dato suave">{titulo}</h3>
      {filas}
    </Columna>
  )
  /** Los elementos con algo apuntado, aunque sea un 0 */
  const suyos = [...new Set(fuentes.map((f) => f.de))].filter(
    (x) => x in ELEMENTOS || x === 'sombra',
  )
  const umbral = combate.activos.find((a) => a.efecto.que === 'umbral')
  return (
    <section>
      <Fila reparte="space-between">
        <h2 className="t-subtitulo">Reducciones</h2>
        {edita && (
          <Accion aria-label="Añadir reducción" onClick={edita}>
            + Añadir
          </Accion>
        )}
      </Fila>
      <div className="dos-mitades">
        <Columna g={24}>
          {grupo('Defensa, 100 puntos dan 1 %', [
            fila('fisica', `Física, DEF ${numero(DEF)}`),
            fila('general', 'General'),
            fila('magica', `Mágica, MDEF ${numero(MDEF)}`),
            fila('espiritual', `Espiritual${puntos}`),
          ])}
          {grupo('Forma del golpe', [
            fila('desgarrante', 'Desgarrante'),
            fila('perforante', 'Perforante', 'ignora la Defensa'),
            fila('contundente', 'Contundente', 'ignora la Defensa'),
          ])}
          {grupo('Alcance', [
            fila('distancia', 'A distancia'),
            fila('cuerpo', 'Cuerpo a cuerpo'),
          ])}
        </Columna>
        <Columna g={24}>
          {grupo('Elementos, se suman', [
            fila('elemental', 'Todos los elementos'),
            ...suyos.map((e) => fila(e, ELEMENTOS[e] ?? 'Sombra')),
          ])}
          {grupo('Origen', [
            fila('demoniaca', 'Demoníaca'),
            fila('maldito', 'Maldita'),
            fila('sagrada', 'Sagrada'),
          ])}
          <p className="suave">
            Ninguna reducción pasa del <b className="t-boton">{TOPE} %</b>.
            {umbral && (
              <>
                {' '}
                Por debajo de{' '}
                <b className="t-boton">
                  {numero(Math.floor(cuanto(umbral.efecto.cantidad, combate.valores)))}
                </b>{' '}
                un golpe físico no hace nada:{' '}
                <Clave pagina="fits">{umbral.nombre}</Clave>.
              </>
            )}
          </p>
        </Columna>
      </div>
    </section>
  )
}
export function Inmunidades({ c, edita }: { c: Calculadora; edita?: () => void }) {
  const grupos = c.hoja.ajustes.inmunidades ?? []
  const cuantas = grupos.reduce((n, g) => n + g.cuales.length, 0)
  return (
    <section style={{ gap: 12 }}>
      <Fila reparte="space-between">
        <h2 className="t-subtitulo">Inmunidades</h2>
        <Fila g={16}>
          {edita && (
            <Accion aria-label="Editar inmunidades" onClick={edita}>
              Editar
            </Accion>
          )}
          <span className="suave">{cuantas}</span>
        </Fila>
      </Fila>
      {grupos.map((g) => (
        <p key={g.cuando} className="suave">
          <b className="t-boton">{g.cuando}.</b>{' '}
          {g.cuales.map((nombre, i) => (
            <Fragment key={nombre}>
              {i > 0 && ', '}
              <Clave pagina="estados">{nombre}</Clave>
            </Fragment>
          ))}
          .
        </p>
      ))}
      {!cuantas && <p className="suave">Ningún estado es imposible para esta hoja.</p>}
    </section>
  )
}
