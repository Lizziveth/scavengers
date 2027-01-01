import { useState } from 'react'
import { useSearchParams } from 'react-router'
import { Apartado } from '../hoja/Apartado.tsx'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { HechoAbierto, Hechos } from '../hoja/Hechos.tsx'
import { EditarTexto } from '../hoja/ventanas/EditarTexto.tsx'
import { useEdicion } from '../lib/ancho.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { nombreDe } from '../lib/hoja/equipo.ts'
import { deClase, useTextos, type Clase, type TextoDeHoja } from '../lib/hoja/textos.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion, EnlaceRosa, Vuelta } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { EnlaceLateral } from '../piezas/Habilidad.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
import './HistoriaDeHoja.css'
/** Los objetos que salen en el capítulo y dónde están ahora */
function Objetos({ hoja, nombres }: { hoja: Hoja; nombres: string[] }) {
  return (
    <aside className="objetos-del-capitulo">
      <h3 className="t-dato suave">Objetos de este capítulo</h3>
      {nombres.map((nombre) => {
        const suyo = hoja.objetos.find((o) => nombreDe(o).includes(nombre))
        let donde = 'Ya no lo tiene'
        if (suyo) donde = suyo.equipado ? 'Equipado' : 'En la mochila'
        return (
          <div key={nombre}>
            <b className="t-boton">{nombre}</b>
            <span className="t-dato suave">{donde}</span>
          </div>
        )
      })}
    </aside>
  )
}
type PropsCapitulo = {
  hoja: Hoja
  capitulos: TextoDeHoja[]
  cual: TextoDeHoja
  edita?: () => void
}
function Capitulo({ hoja, capitulos, cual: c, edita }: PropsCapitulo) {
  const i = capitulos.indexOf(c)
  const [antes, luego] = [capitulos[i - 1], capitulos[i + 1]]
  return (
    <article className="capitulo">
      <Fila g={16} style={{ flexWrap: 'wrap' }}>
        <h2 className="t-titulo">{c.titulo}</h2>
        {c.privada && <Badge>Solo para ti y el GM</Badge>}
        {edita && <Accion onClick={edita}>Editar</Accion>}
      </Fila>
      <div className="texto-y-objetos">
        <Prosa relato capital={!!c.contenido}>
          {c.contenido || '[texto del capítulo]'}
        </Prosa>
        {!!c.datos.objetos?.length && <Objetos hoja={hoja} nombres={c.datos.objetos} />}
      </div>
      {(antes || luego) && (
        <nav className="otros-capitulos" aria-label="Otros capítulos">
          {antes ? <Vuelta a={`?capitulo=${antes.id}`}>{antes.titulo}</Vuelta> : <i />}
          {luego && (
            <EnlaceRosa to={`?capitulo=${luego.id}`}>
              Siguiente: {luego.titulo}
            </EnlaceRosa>
          )}
        </nav>
      )}
    </article>
  )
}
export default function HistoriaDeHoja() {
  const hoja = useHojaActual()
  const puede = useEdicion(hoja.dueno)
  const { data: textos, error, mutate } = useTextos(hoja.id)
  const [notas] = useSearchParams()
  const [editando, setEditando] = useState<{ clase: Clase; texto?: TextoDeHoja }>()
  const capitulos = deClase(textos ?? [], 'capitulo')
  const hechos = deClase(textos ?? [], 'hecho')
  const pedido = Number(notas.get('capitulo'))
  // Al entrar, el primero que ya tenga algo escrito
  const cual =
    capitulos.find((c) => c.id === pedido) ??
    capitulos.find((c) => c.contenido) ??
    capitulos[0]
  /** Un hecho con descripción, en lugar del capítulo */
  const hecho = hechos.find(
    (h) => h.datos.descripcion && h.id === Number(notas.get('hecho')),
  )
  const nuevo = editando?.clase === 'hecho' ? hechos[0] : capitulos.at(-1)
  const orden = (nuevo?.orden ?? 0) + (editando?.clase === 'hecho' ? -1 : 1)
  const anade = (clase: Clase) => (puede ? () => setEditando({ clase }) : undefined)
  return (
    <div className="margen">
      <title>{`${hoja.nombre}, historia, Scavengers`}</title>
      <CabeceraCompacta hoja={hoja} fondo={144} />
      <div className="cuerpo-de-historia">
        {error && <NoCarga que="la historia" reintenta={() => mutate()} />}
        {!textos && !error && <Cargando filas={6} />}
        {textos && (
          <>
            <Columna g={56}>
              <Apartado titulo="Capítulos" anade={anade('capitulo')}>
                <nav aria-label="Capítulos">
                  {capitulos.map((c) => (
                    <EnlaceLateral
                      key={c.id}
                      a={`?capitulo=${c.id}`}
                      texto={c.titulo}
                      activo={c === cual && !hecho}
                    />
                  ))}
                  {!capitulos.length && <p className="suave">[capítulos]</p>}
                </nav>
              </Apartado>
              <Apartado titulo="Hechos del rol" g={16} anade={anade('hecho')}>
                <Hechos
                  lista={hechos}
                  abierto={hecho}
                  edita={
                    puede
                      ? (texto) => setEditando({ clase: 'hecho', texto })
                      : undefined
                  }
                />
              </Apartado>
            </Columna>
            {hecho ? (
              <HechoAbierto
                h={hecho}
                edita={
                  puede
                    ? () => setEditando({ clase: 'hecho', texto: hecho })
                    : undefined
                }
              />
            ) : cual ? (
              <Capitulo
                hoja={hoja}
                capitulos={capitulos}
                cual={cual}
                edita={
                  puede
                    ? () => setEditando({ clase: 'capitulo', texto: cual })
                    : undefined
                }
              />
            ) : (
              <Columna g={24} alinea="flex-start">
                <p className="t-lore suave">
                  {hoja.nombre} todavía no ha contado su historia.
                </p>
                {puede && (
                  <Boton tipo="primario" onClick={anade('capitulo')}>
                    Escribir el primer capítulo
                  </Boton>
                )}
              </Columna>
            )}
          </>
        )}
      </div>
      {editando && (
        <EditarTexto
          hoja={hoja}
          {...editando}
          orden={orden}
          cierra={() => setEditando(undefined)}
        />
      )}
    </div>
  )
}
