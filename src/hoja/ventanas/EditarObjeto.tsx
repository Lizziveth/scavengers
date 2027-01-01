import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import {
  BONOS,
  efectoDe,
  equipadoEn,
  modificado,
  nombreDe,
  PUESTOS,
} from '../../lib/hoja/equipo.ts'
import { useObjetos } from '../../lib/hoja/pedir.ts'
import type { Hoja, Objeto } from '../../lib/hoja/tipos.ts'
import { useSubida } from '../../lib/subida.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { CampoNumero, Numero } from '../../piezas/Numero.tsx'
import { Panel } from '../../piezas/Panel.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { Archivo } from '../../piezas/SubeImagen.tsx'
import { EfectoDeObjeto } from '../calculadora/EfectoDeObjeto.tsx'
import { Silueta } from '../Puesto.tsx'
const NUEVO = {
  nombre: '',
  cantidad: 1,
  puesto: null as string | null,
  mejora: 0,
  bonos: {} as Objeto['bonos'],
  cartas: [] as Objeto['cartas'],
  efecto: null as string | null,
  imagen: null as string | null,
}
type Datos = typeof NUEVO & { objeto_id?: number | null }
type Props = {
  hoja: Hoja
  /** Sin objeto, es uno nuevo */
  objeto?: Objeto
  /** Para uno nuevo, el puesto que se ha pulsado */
  puesto?: string
  cierra: () => void
}
/** "Aguja del Guardatiempo +5" → el nombre y su mejora */
function separa(texto: string) {
  const [, nombre, mejora] = texto.trim().match(/^(.*?)(?: \+(\d+))?$/) ?? []
  return { nombre: nombre ?? '', mejora: Number(mejora ?? 0) }
}
export function EditarObjeto({ hoja, objeto, puesto, cierra }: Props) {
  const { guardaObjeto, borraObjeto, equipa } = useAcciones(hoja)
  const { data: catalogo = [] } = useObjetos(!objeto)
  const [d, setD] = useState<Datos>(() =>
    objeto
      ? {
          nombre: objeto.nombre,
          cantidad: objeto.cantidad,
          puesto: objeto.puesto,
          mejora: objeto.mejora,
          bonos: objeto.bonos,
          cartas: objeto.cartas,
          efecto: efectoDe(objeto),
          imagen: objeto.imagen ?? objeto.objeto?.imagen ?? null,
        }
      : { ...NUEVO, puesto: puesto ?? null },
  )
  const [texto, setTexto] = useState(objeto ? nombreDe(objeto) : '')
  const [carta, setCarta] = useState<number | null>(null)
  const [falta, setFalta] = useState(false)
  const [borrando, setBorrando] = useState(false)
  const cambia = (cambios: Partial<Datos>) =>
    setD((antes) => ({ ...antes, ...cambios }))
  const { estado, elige } = useSubida((imagen) => cambia({ imagen }))
  const sp = hoja.recursos.sp?.nombre ?? 'SP'
  /** Uno nuevo se equipa solo si su puesto está libre */
  const cabe = !!d.puesto && !equipadoEn(hoja.objetos, d.puesto)
  function vuelve() {
    if (!objeto?.objeto) return
    const { nombre, efecto, bonos } = objeto.objeto
    setTexto(nombreDe({ ...objeto, nombre }))
    cambia({ efecto, bonos })
  }
  const cosa = d.puesto?.toLowerCase().replace(/ \d$/, '') ?? 'objeto'
  async function guarda() {
    const { nombre, mejora } = separa(texto)
    if (!nombre) return setFalta(true)
    const { puesto: hueco, ...resto } = d
    const datos = { ...resto, nombre, mejora }
    if (!objeto) {
      const bien = await guardaObjeto(null, { ...datos, puesto: hueco, equipado: cabe })
      if (bien) cierra()
      return
    }
    const sinPuesto = hueco ? {} : { puesto: null, equipado: false }
    const guardado = objeto.equipado ? { ...datos, ...sinPuesto } : { ...d, ...datos }
    if (!(await guardaObjeto(objeto, guardado))) return
    if (objeto.equipado && hueco && hueco !== objeto.puesto) await equipa(objeto, hueco)
    cierra()
  }
  function copia(slug: string) {
    const o = catalogo.find((x) => x.slug === slug)
    if (!o) return
    const hueco = o.puesto === 'Accesorio' ? (puesto ?? 'Accesorio 1') : o.puesto
    setTexto(o.nombre)
    cambia({
      objeto_id: o.id,
      puesto: hueco,
      bonos: o.bonos,
      cartas: Array(o.ranuras).fill(null),
      efecto: null,
    })
  }
  if (borrando && objeto) {
    return (
      <Confirmar
        titulo={`Borrar ${cosa}`}
        texto={`${objeto.nombre} sale del inventario, con sus cartas.`}
        boton={`Borrar ${cosa}`}
        confirma={() => borraObjeto(objeto)}
        cierra={cierra}
      />
    )
  }
  const enCarta = carta === null ? null : d.cartas[carta]
  const cambiaCarta = (cambios: { nombre?: string; efecto?: string }) => {
    const nueva = { nombre: '', efecto: '', ...enCarta, ...cambios }
    const vacia = !nueva.nombre && !nueva.efecto
    cambia({
      cartas: d.cartas.map((c, i) => (i === carta ? (vacia ? null : nueva) : c)),
    })
  }
  return (
    <Panel
      titulo={objeto ? 'Editar objeto' : 'Nuevo objeto'}
      cierra={cierra}
      pie={
        <>
          {objeto && <Boton onClick={() => setBorrando(true)}>Borrar</Boton>}
          <Fila g={8} llena reparte="flex-end">
            <Boton onClick={cierra}>Cancelar</Boton>
            <Boton tipo="primario" onClick={guarda}>
              Guardar {cosa}
            </Boton>
          </Fila>
        </>
      }
    >
      {!objeto && catalogo.length > 0 && (
        <Selector
          etiqueta="Copiar uno de Mecánicas"
          vacio="Ninguno, es propio"
          opciones={catalogo.map((o) => [o.slug, o.nombre] as const)}
          onChange={(e) => copia(e.target.value)}
        />
      )}
      <Fila g={24} alinea="flex-end">
        <div className="nicho f-nicho" style={{ width: 128, height: 128 }}>
          {d.imagen ? (
            <img className="foto" src={d.imagen} alt="" />
          ) : (
            d.puesto && <Silueta puesto={d.puesto} />
          )}
        </div>
        <Columna g={8} llena alinea="stretch">
          <Selector
            etiqueta="Puesto"
            vacio="Mochila, sin puesto"
            opciones={PUESTOS}
            value={d.puesto ?? ''}
            onChange={(e) => cambia({ puesto: e.target.value || null })}
          />
          <label className="accion" style={{ alignSelf: 'flex-start' }}>
            {estado === 'subiendo' && 'Subiendo…'}
            {estado === 'grande' && 'Pesa demasiado, prueba otra'}
            {estado === 'fallo' && 'No se ha podido subir'}
            {!estado && 'Cambiar imagen'}
            <Archivo nombre="Imagen del objeto" elige={elige} />
          </label>
        </Columna>
      </Fila>
      <CampoTexto
        etiqueta="Nombre"
        value={texto}
        error={falta && !texto.trim() ? 'Falta el nombre' : undefined}
        onChange={(e) => setTexto(e.target.value)}
      />
      <CampoTexto
        etiqueta="Efecto"
        value={d.efecto ?? ''}
        placeholder="[qué hace]"
        onChange={(e) => cambia({ efecto: e.target.value || null })}
      />
      {!d.puesto && (
        <CampoNumero
          etiqueta="Cantidad"
          valor={d.cantidad}
          cambia={(n) => cambia({ cantidad: Math.max(0, Math.round(n)) })}
        />
      )}
      {d.puesto && (
        <>
          <Columna g={8}>
            <h3 className="t-boton">Bonos</h3>
            <div className="rejilla-de-bonos">
              {BONOS.map((b) => {
                const v = d.bonos[b]
                const pone = (n: number | string) => {
                  const { [b]: _antes, ...resto } = d.bonos
                  cambia({ bonos: n ? { ...resto, [b]: n } : resto })
                }
                return (
                  <label key={b}>
                    <span className="t-dato suave">{b === 'SP' ? sp : b}</span>
                    {typeof v === 'string' ? (
                      <input
                        className="hueco"
                        value={v}
                        onChange={(e) => pone(e.target.value)}
                      />
                    ) : (
                      <Numero valor={typeof v === 'number' ? v : 0} cambia={pone} />
                    )}
                  </label>
                )
              })}
            </div>
          </Columna>
          <Columna g={4}>
            <Fila reparte="space-between">
              <h3 className="t-boton">Cartas</h3>
              <Accion onClick={() => cambia({ cartas: [...d.cartas, null] })}>
                + Ranura de carta
              </Accion>
            </Fila>
            <Fila g={16} style={{ flexWrap: 'wrap' }}>
              {d.cartas.map((c, i) => (
                <button
                  key={i}
                  type="button"
                  className={c ? 'ranura' : 'ranura vacia'}
                  aria-label={c ? undefined : `Ranura ${i + 1}, vacía`}
                  aria-expanded={carta === i}
                  onClick={() => setCarta(carta === i ? null : i)}
                >
                  {c?.nombre}
                </button>
              ))}
            </Fila>
          </Columna>
          {carta !== null && carta < d.cartas.length && (
            <Columna g={8}>
              <CampoTexto
                etiqueta="Nombre de la carta"
                value={enCarta?.nombre ?? ''}
                onChange={(e) => cambiaCarta({ nombre: e.target.value })}
              />
              <CampoTexto
                etiqueta="Qué hace la carta"
                value={enCarta?.efecto ?? ''}
                onChange={(e) => cambiaCarta({ efecto: e.target.value })}
              />
              <Accion
                style={{ alignSelf: 'flex-start' }}
                onClick={() => {
                  cambia({ cartas: d.cartas.filter((_, i) => i !== carta) })
                  setCarta(null)
                }}
              >
                Quitar esta ranura
              </Accion>
            </Columna>
          )}
        </>
      )}
      {objeto && d.puesto && <EfectoDeObjeto hoja={hoja} objeto={objeto} />}
      {objeto && modificado(objeto) && (
        <Fila g={16}>
          <span className="t-dato suave">Modificado en esta hoja.</span>
          <Accion onClick={vuelve}>Volver al original</Accion>
        </Fila>
      )}
      {!objeto && !d.objeto_id && (
        <p className="t-dato suave">Al guardarlo sale también en la wiki.</p>
      )}
      {!objeto && d.puesto && (
        <p className="t-dato suave">
          {cabe
            ? 'Se equipa al guardarlo.'
            : 'Ese puesto está ocupado: se guarda en la mochila.'}
        </p>
      )}
    </Panel>
  )
}
