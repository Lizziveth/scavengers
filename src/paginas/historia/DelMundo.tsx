import { useState } from 'react'
import { useParams } from 'react-router'
import { EditarMundo } from '../../historia/EditarMundo.tsx'
import { FilaDeSesion } from '../../historia/FilaDeSesion.tsx'
import { apareceEn, deEncuadre } from '../../lib/historia/aparece.ts'
import { useMundo, useSesiones } from '../../lib/historia/pedir.ts'
import { TIPOS_DE_MUNDO, type TipoDeMundo } from '../../lib/historia/tipos.ts'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { letraDelNombre } from '../../lib/mecanicas/nombre.ts'
import { useQuien } from '../../lib/quien.ts'
import { direccion } from '../../lib/retrato.ts'
import { Escenario } from '../../marco/TituloDePagina.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion, Vuelta } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import { Prosa } from '../../piezas/Prosa.tsx'
import NoExiste from '../NoExiste.tsx'
import '../mecanicas/Raza.css'
import './DelMundo.css'
export default function DelMundo() {
  const { slug } = useParams()
  const { esGM } = useQuien()
  const { data, error, mutate } = useMundo()
  const { data: sesiones = [] } = useSesiones()
  const { data: personajes = [] } = usePersonajes()
  const [edita, setEdita] = useState(false)
  const c = data?.find((x) => x.slug === slug && x.tipo !== 'hito')
  if (data && !c) return <NoExiste />
  if (!c) {
    return (
      <div className="margen" style={{ paddingTop: 40 }}>
        {error ? (
          <NoCarga que="el mundo" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </div>
    )
  }
  const escena = c.escena ?? (c.imagen && direccion(c.imagen, '296x376'))
  const suHoja = personajes.find((p) => p.nombre === c.nombre)?.id
  const suyas = sesiones.filter((s) => apareceEn(c.nombre, s, suHoja))
  const [queEs] = TIPOS_DE_MUNDO[c.tipo as TipoDeMundo]
  const falta =
    c.tipo === 'personaje'
      ? `[Historia de ${c.nombre}: de dónde viene, cómo conoció al grupo y qué quiere.]`
      : `[Historia de ${c.nombre}]`
  return (
    <>
      <title>{`${c.nombre}, Scavengers`}</title>
      {escena ? (
        <div className="escena-del-mundo">
          <img src={escena} alt="" style={deEncuadre(c.encuadre)} />
          <i className="fundido-izquierda" />
          <i className="fundido-abajo" />
        </div>
      ) : (
        <Escenario alto={560} />
      )}
      <header className="margen portada-del-mundo">
        <Vuelta a="/historia/mundo">Mundo</Vuelta>
        <h1 className={letraDelNombre(c.nombre, 9)}>{c.nombre}</h1>
        <Fila g={16} style={{ flexWrap: 'wrap', rowGap: 4 }}>
          <p className="t-lore suave">{c.subtitulo ?? queEs}</p>
          {c.oculta && <Badge>Oculto</Badge>}
          {esGM && <Accion onClick={() => setEdita(true)}>Editar entrada</Accion>}
        </Fila>
        <Prosa relato>{c.contenido || falta}</Prosa>
      </header>
      <div className="margen con-ficha del-mundo">
        {c.ficha.length > 0 && (
          <aside className="ficha-de-raza f-superficie">
            <h2 className="t-subtitulo">Ficha</h2>
            <Columna g={12}>
              {c.ficha.map(([nombre, valor]) => (
                <Dato key={nombre} nombre={nombre}>
                  {valor || `[${nombre.toLowerCase()}]`}
                </Dato>
              ))}
            </Columna>
          </aside>
        )}
        <Columna g={16}>
          <h2 className="t-titulo-medio">Aparece en</h2>
          <div>
            {suyas.map((s) => (
              <FilaDeSesion key={s.id} sesion={s} />
            ))}
            {!suyas.length && <p className="suave">Ninguna sesión, por ahora.</p>}
          </div>
        </Columna>
      </div>
      {edita && <EditarMundo cosa={c} orden={c.orden} cierra={() => setEdita(false)} />}
    </>
  )
}
