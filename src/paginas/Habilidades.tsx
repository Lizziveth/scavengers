import { useDeferredValue, useState, type ReactNode } from 'react'
import { useSearchParams } from 'react-router'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { EditarHabilidad } from '../hoja/ventanas/EditarHabilidad.tsx'
import { useVentanas } from '../hoja/ventanas/useVentanas.tsx'
import { useEdicion, useEstrecha } from '../lib/ancho.ts'
import { coincide } from '../lib/buscar.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { agrupar, type Habilidad } from '../lib/hoja/habilidades.ts'
import { useOrigenes, useSusHabilidades } from '../lib/hoja/pedir.ts'
import { Busqueda } from '../piezas/Busqueda.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
import { Grupo } from '../piezas/Grupo.tsx'
import {
  EnlaceLateral,
  FilaDeHabilidad,
  FiltrosDeTipo,
  HabilidadAbierta,
} from '../piezas/Habilidad.tsx'
import './Habilidades.css'
const TIPOS_DE_ORIGEN = [
  ['clase', 'Clases'],
  ['raza', 'Razas'],
  ['poder', 'Otros poderes'],
] as const
const PROPIAS = 'propias'
const habilidades = (n: number) => `${n} ${n === 1 ? 'habilidad' : 'habilidades'}`
function cuenta(lista: Habilidad[]) {
  const n: Record<string, number> = {}
  for (const h of lista) n[h.tipo] = (n[h.tipo] ?? 0) + 1
  return n
}
export default function Habilidades() {
  const hoja = useHojaActual()
  const puede = useEdicion(hoja.dueno)
  const { data: origenes = [] } = useOrigenes()
  const { data: todas, error, mutate } = useSusHabilidades(hoja)
  const [notas, setNotas] = useSearchParams()
  const [abierta, setAbierta] = useState<number | null>(null)
  const [editando, setEditando] = useState<Habilidad | 'nueva' | null>(null)
  const [texto, setTexto] = useState('')
  const buscado = useDeferredValue(texto.trim())
  const { ventana, abre } = useVentanas(hoja)
  const estrecha = useEstrecha()
  // Las que solo son una cuenta, como Slash y Bash juntas, van en la calculadora
  const lista = (todas ?? []).filter((h) => h.donde !== 'calculadora')
  const familias = agrupar(hoja, origenes, lista)
  const propias = lista.filter((h) => h.propia)
  const tipo = notas.get('tipo') ?? ''
  // Lo elegido en el índice. Al entrar, el primer grupo de la primera clase
  const de = notas.get('de') ?? familias[0]?.origen.slug
  const familia = familias.find((f) => f.origen.slug === de)
  const pedido = notas.get('de') ? notas.get('grupo') : familias[0]?.grupos[0]?.nombre
  const grupo = familia?.grupos.find((g) => g.nombre === pedido)
  const elegidas = de === PROPIAS ? propias : (grupo?.lista ?? familia?.lista ?? [])
  const base = buscado
    ? lista.filter((h) => coincide(buscado, h.nombre, h.efecto, h.formula, h.elemento))
    : elegidas
  const vistas = tipo ? base.filter((h) => h.tipo === tipo) : base
  let titulo = de === PROPIAS ? 'Personalizadas' : (grupo?.nombre ?? familia?.rotulo)
  let debajo = `${grupo ? `${familia?.rotulo}, ` : ''}${habilidades(elegidas.length)}`
  if (buscado) {
    titulo = 'Resultados'
    debajo = `${base.length} de ${lista.length}`
  }
  const a = (origen: string, suGrupo?: string) => {
    const p = new URLSearchParams({ de: origen, ...(suGrupo && { grupo: suGrupo }) })
    if (tipo) p.set('tipo', tipo)
    return `?${p}`
  }
  const eligeTipo = (nuevo: string) =>
    setNotas(
      (antes) => {
        if (nuevo) antes.set('tipo', nuevo)
        else antes.delete('tipo')
        return antes
      },
      { replace: true, preventScrollReset: true },
    )
  const anade = (que: 'clase' | 'raza' | 'poder') => () =>
    abre({ que: 'anade', tipo: que })
  const vacia = !!todas && !lista.length
  return (
    <div className="margen">
      <title>{`${hoja.nombre}, habilidades, Scavengers`}</title>
      <CabeceraCompacta hoja={hoja} fondo={280} />
      <div style={{ marginTop: -8 }}>
        <FiltrosDeTipo
          cuentas={cuenta(base)}
          elegido={tipo}
          elige={eligeTipo}
          apagados={!lista.length}
        />
      </div>
      {error && (
        <div style={{ paddingTop: 80 }}>
          <NoCarga que="las habilidades" reintenta={() => mutate()} />
        </div>
      )}
      {!todas && !error && (
        <div style={{ paddingTop: 80 }}>
          <Cargando filas={8} />
        </div>
      )}
      {vacia && (
        <SinHabilidades
          abre={
            puede
              ? [
                  anade('clase'),
                  anade('raza'),
                  anade('poder'),
                  () => setEditando('nueva'),
                ]
              : undefined
          }
        />
      )}
      {lista.length > 0 && (
        <div className="cuerpo-habilidades">
          <Indice cerrado={estrecha} elegido={`${titulo} ${debajo}`}>
            {TIPOS_DE_ORIGEN.map(([suTipo, nombre]) => {
              const suyas = familias.filter((f) => f.origen.tipo === suTipo)
              if (!suyas.length) return null
              return (
                <div key={suTipo}>
                  <h2 className="t-dato suave">{nombre}</h2>
                  {suyas.map((f) => (
                    <div key={f.origen.id}>
                      <EnlaceLateral
                        a={a(f.origen.slug)}
                        texto={f.rotulo}
                        cuantas={f.lista.length}
                        activo={!buscado && f === familia && !grupo}
                      />
                      {f.grupos.length > 0 && (
                        <div className="grupos">
                          {f.grupos.map((g) => (
                            <EnlaceLateral
                              key={g.nombre}
                              a={a(f.origen.slug, g.nombre)}
                              texto={g.nombre}
                              cuantas={g.lista.length}
                              activo={!buscado && g === grupo}
                            />
                          ))}
                        </div>
                      )}
                    </div>
                  ))}
                </div>
              )
            })}
            {(puede || propias.length > 0) && (
              <div>
                <Fila reparte="space-between" style={{ paddingRight: 16 }}>
                  <h2 className="t-dato suave">Personalizadas</h2>
                  {puede && (
                    <Accion
                      aria-label="Añadir habilidad"
                      onClick={() => setEditando('nueva')}
                    >
                      + Añadir
                    </Accion>
                  )}
                </Fila>
                {propias.length > 0 && (
                  <EnlaceLateral
                    a={a(PROPIAS)}
                    texto="Creadas para esta hoja"
                    cuantas={propias.length}
                    activo={!buscado && de === PROPIAS}
                  />
                )}
              </div>
            )}
          </Indice>
          <Columna g={16} style={{ minWidth: 0 }}>
            <div className="encabezado-de-lista">
              <Fila g={16} alinea="baseline">
                <h2 className="t-titulo-medio">{titulo}</h2>
                <span className="suave">{debajo}</span>
              </Fila>
              <Busqueda
                texto={`Buscar entre las ${lista.length}`}
                valor={texto}
                cambia={setTexto}
              />
            </div>
            <div>
              {vistas.map((h) =>
                h.id === abierta ? (
                  <HabilidadAbierta
                    key={h.id}
                    {...h}
                    cierra={() => setAbierta(null)}
                    edita={puede ? () => setEditando(h) : undefined}
                  />
                ) : (
                  <FilaDeHabilidad key={h.id} {...h} abre={() => setAbierta(h.id)} />
                ),
              )}
              {!vistas.length && (
                <Vacio>
                  {buscado
                    ? `Ninguna habilidad tiene “${buscado}”.`
                    : 'Ninguna de estas es de ese tipo.'}
                </Vacio>
              )}
            </div>
          </Columna>
        </div>
      )}
      {ventana}
      {editando && (
        <EditarHabilidad
          hoja={hoja}
          familias={familias}
          habilidad={editando === 'nueva' ? undefined : editando}
          sitio={familia && { origen_id: familia.origen.id, grupo: grupo?.nombre }}
          cierra={() => setEditando(null)}
        />
      )}
    </div>
  )
}
type PropsIndice = { cerrado: boolean; elegido: string; children: ReactNode }
/** A la izquierda en escritorio. En tableta y móvil, plegado encima de la lista */
function Indice({ cerrado, elegido, children }: PropsIndice) {
  const lista = <nav aria-label="Clases, razas y poderes">{children}</nav>
  if (!cerrado) return lista
  return (
    // Al elegir otra cosa se vuelve a dibujar, y por eso se cierra
    <Grupo key={elegido} fino titulo="Clases, razas y poderes" recuento="Elegir">
      {lista}
    </Grupo>
  )
}
const APARTADOS = [
  ['Clase', 'Al elegirla se copian sus habilidades'],
  ['Raza', 'Al elegirla se copian sus habilidades'],
  ['Otros poderes', 'Lo que dan un arma, un espíritu o un pacto'],
  ['Personalizadas', 'Las que creas tú para esta hoja'],
]
function SinHabilidades({ abre }: { abre?: (() => void)[] }) {
  return (
    <div style={{ paddingTop: 56 }}>
      {APARTADOS.map(([nombre, nota], i) => (
        <Fila key={nombre} reparte="space-between" className="apartado-de-habilidades">
          <Columna>
            <h2 className="t-titulo-medio">{nombre}</h2>
            <span className="t-dato suave">{nota}</span>
          </Columna>
          {abre && <Accion onClick={abre[i]}>+ Añadir</Accion>}
        </Fila>
      ))}
    </div>
  )
}
