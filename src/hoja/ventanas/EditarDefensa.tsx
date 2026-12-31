import { useState, type ReactNode } from 'react'
import { DANOS, ESCUDOS } from '../../lib/calculadora/tipos.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { CUALES } from '../../lib/calculadora/vida.ts'
import type { Atajo, Reduccion } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { CampoNumero, Numero } from '../../piezas/Numero.tsx'
import { Panel } from '../../piezas/Panel.tsx'
type Grupo = { cuando: string; cuales: string }
const cambiaEn = <T,>(lista: T[], i: number, cambios: Partial<T>) =>
  lista.map((x, n) => (n === i ? { ...x, ...cambios } : x))
const quitaDe = <T,>(lista: T[], i: number) => lista.filter((_, n) => n !== i)
type PropsApartado = {
  titulo: string
  anade: () => void
  /** Lo que oye quien usa un lector de pantalla */
  que: string
  children: ReactNode
}
function Apartado({ titulo, anade, que, children }: PropsApartado) {
  return (
    <Columna g={8}>
      <Fila reparte="space-between">
        <h3 className="t-boton">{titulo}</h3>
        <Accion aria-label={`Añadir ${que}`} onClick={anade}>
          + Añadir
        </Accion>
      </Fila>
      {children}
    </Columna>
  )
}
export function EditarDefensa({ c, cierra }: { c: Calculadora; cierra: () => void }) {
  const { hoja } = c
  const { ajustes, recursos } = hoja
  const [escudos, setEscudos] = useState(recursos.escudos ?? {})
  const [reducciones, setReducciones] = useState<Reduccion[]>(ajustes.reducciones ?? [])
  const [grupos, setGrupos] = useState<Grupo[]>(() =>
    (ajustes.inmunidades ?? []).map((g) => ({ ...g, cuales: g.cuales.join(', ') })),
  )
  const [vida, setVida] = useState<Atajo[]>(ajustes.atajos?.vida ?? [])
  const [suyos, setSuyos] = useState<Atajo[]>(ajustes.atajos?.sp ?? [])
  const sp = recursos.sp?.nombre ?? 'SP'
  const puestas = hoja.objetos.filter((o) => o.equipado).map((o) => o.nombre)
  async function guarda() {
    const inmunidades = grupos
      .map((g) => ({
        cuando: g.cuando.trim() || 'Siempre',
        cuales: g.cuales
          .split(',')
          .map((x) => x.trim())
          .filter(Boolean),
      }))
      .filter((g) => g.cuales.length)
    const conNombre = (lista: Atajo[]) => lista.filter(([nombre]) => nombre.trim())
    const bien = await c.guardaDefensa(
      {
        reducciones: reducciones.filter((r) => r.nombre.trim()),
        inmunidades,
        atajos: { vida: conNombre(vida), sp: conNombre(suyos) },
      },
      { ...recursos, escudos },
    )
    if (bien) cierra()
  }
  const atajos = (nombre: string, lista: Atajo[], pone: (x: Atajo[]) => void) => (
    <Apartado
      titulo={`Atajos de ${nombre}`}
      que={`atajo de ${nombre}`}
      anade={() => pone([...lista, ['', 0]])}
    >
      {lista.map(([de, n], i) => (
        <div key={i} className="fila-editable">
          <input
            className="hueco"
            aria-label={`Atajo de ${nombre} ${i + 1}`}
            placeholder="Regeneración"
            value={de}
            onChange={(e) =>
              pone(lista.map((x, k) => (k === i ? [e.target.value, x[1]] : x)))
            }
          />
          <Numero
            aria-label={`Cuánto da el atajo ${i + 1} de ${nombre}, en %`}
            valor={n}
            cambia={(x) => pone(lista.map((y, k) => (k === i ? [y[0], x] : y)))}
          />
          <Accion
            aria-label={`Quitar el atajo ${de}`}
            onClick={() => pone(quitaDe(lista, i))}
          >
            Quitar
          </Accion>
        </div>
      ))}
    </Apartado>
  )
  return (
    <Panel
      titulo="Defensa"
      cierra={cierra}
      ancho={560}
      g={24}
      pie={
        <Fila g={8} llena reparte="flex-end">
          <Boton onClick={cierra}>Cancelar</Boton>
          <Boton tipo="primario" onClick={guarda}>
            Guardar defensa
          </Boton>
        </Fila>
      }
    >
      <p className="t-dato suave">
        Los fits, el equipo y los modificadores se cuentan solos. Aquí va lo demás: lo
        que dan las pasivas y lo que te pone otra persona.
      </p>
      <div className="tercios">
        {CUALES.map((cual) => (
          <CampoNumero
            key={cual}
            etiqueta={ESCUDOS[cual]}
            valor={escudos[cual]?.puesto ?? 0}
            decimales={0}
            cambia={(puesto) =>
              setEscudos({ ...escudos, [cual]: { puesto: Math.max(0, puesto) } })
            }
          />
        ))}
      </div>
      <Apartado
        titulo="Reducciones, en %"
        que="reducción"
        anade={() =>
          setReducciones([...reducciones, { de: 'general', nombre: '', cantidad: 0 }])
        }
      >
        {reducciones.map((r, i) => (
          <div key={i} className="fila-editable con-tipo">
            <input
              className="hueco"
              aria-label={`Nombre de la reducción ${i + 1}`}
              placeholder="De dónde viene"
              value={r.nombre}
              onChange={(e) =>
                setReducciones(cambiaEn(reducciones, i, { nombre: e.target.value }))
              }
            />
            <select
              className="hueco"
              aria-label={`De qué protege ${r.nombre}`}
              value={r.de}
              onChange={(e) =>
                setReducciones(cambiaEn(reducciones, i, { de: e.target.value }))
              }
            >
              {Object.entries(DANOS).map(([de, texto]) => (
                <option key={de} value={de}>
                  {texto}
                </option>
              ))}
            </select>
            <Numero
              aria-label={`Cuánto reduce ${r.nombre}, en %`}
              valor={r.cantidad}
              cambia={(cantidad) =>
                setReducciones(cambiaEn(reducciones, i, { cantidad }))
              }
            />
            <Accion
              aria-label={`Quitar la reducción ${r.nombre}`}
              onClick={() => setReducciones(quitaDe(reducciones, i))}
            >
              Quitar
            </Accion>
            <label className="solo-con">
              <span className="t-dato suave">Cuenta</span>
              <select
                className="hueco"
                value={r.objeto ?? ''}
                onChange={(e) =>
                  setReducciones(
                    cambiaEn(reducciones, i, { objeto: e.target.value || undefined }),
                  )
                }
              >
                <option value="">Siempre</option>
                {[...new Set([...puestas, ...(r.objeto ? [r.objeto] : [])])].map(
                  (o) => (
                    <option key={o} value={o}>
                      Con {o}
                    </option>
                  ),
                )}
              </select>
            </label>
          </div>
        ))}
      </Apartado>
      <Apartado
        titulo="Inmunidades"
        que="grupo de inmunidades"
        anade={() => setGrupos([...grupos, { cuando: '', cuales: '' }])}
      >
        {grupos.map((g, i) => (
          <Columna key={i} g={8}>
            <CampoTexto
              etiqueta="Cuándo"
              placeholder="Siempre"
              value={g.cuando}
              onChange={(e) =>
                setGrupos(cambiaEn(grupos, i, { cuando: e.target.value }))
              }
            />
            <CampoLargo
              etiqueta="A qué, separado por comas"
              value={g.cuales}
              onChange={(e) =>
                setGrupos(cambiaEn(grupos, i, { cuales: e.target.value }))
              }
            />
            <Accion
              style={{ alignSelf: 'flex-start' }}
              onClick={() => setGrupos(quitaDe(grupos, i))}
            >
              Quitar este grupo
            </Accion>
          </Columna>
        ))}
      </Apartado>
      {atajos('Vida', vida, setVida)}
      {atajos(sp, suyos, setSuyos)}
    </Panel>
  )
}
