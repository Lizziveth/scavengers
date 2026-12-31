import { useState } from 'react'
import { Link } from 'react-router'
import { EditarMundo } from '../../historia/EditarMundo.tsx'
import { Imagen } from '../../mecanicas/Imagen.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { useMundo } from '../../lib/historia/pedir.ts'
import {
  TIPOS_DE_MUNDO,
  type DelMundo,
  type TipoDeMundo,
} from '../../lib/historia/tipos.ts'
import { useNota } from '../../lib/notas.ts'
import { useQuien } from '../../lib/quien.ts'
import { direccion } from '../../lib/retrato.ts'
import { useWiki } from '../../lib/wiki.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Boton } from '../../piezas/Boton.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
import './Mundo.css'
const FILTROS = {
  todos: 'Todos',
  personaje: TIPOS_DE_MUNDO.personaje[1],
  lugar: TIPOS_DE_MUNDO.lugar[1],
  faccion: TIPOS_DE_MUNDO.faccion[1],
  criatura: TIPOS_DE_MUNDO.criatura[1],
}
function FichaDeMundo({ cosa: c }: { cosa: DelMundo }) {
  const { esGM } = useQuien()
  const { guarda } = useWiki('mundo')
  const arco = c.tipo === 'personaje'
  return (
    <article className={arco ? 'ficha-de-mundo en-arco' : 'ficha-de-mundo'}>
      <Imagen
        imagen={c.imagen && direccion(c.imagen, '296x408')}
        estilo={{ width: 200 }}
        arco={arco}
        rombo
        sube={
          esGM && !c.imagen
            ? (imagen) => void guarda(c.id, { imagen }, c.nombre)
            : undefined
        }
      />
      <h2 className="t-subtitulo">
        <Link to={c.slug}>{c.nombre}</Link>
      </h2>
      <span className="t-dato laton">
        {TIPOS_DE_MUNDO[c.tipo as TipoDeMundo][0]}
        {c.oculta && ', oculto'}
      </span>
      <p className="suave">{c.resumen ?? '[descripción]'}</p>
    </article>
  )
}
export default function Mundo() {
  const { esGM } = useQuien()
  const { data, error, mutate } = useMundo()
  const [elegido, elige] = useNota('tipo')
  const [nueva, setNueva] = useState(false)
  const tipo = elegido in TIPOS_DE_MUNDO ? (elegido as TipoDeMundo) : 'todos'
  const todo = (data ?? []).filter((c) => c.tipo !== 'hito')
  const lista = tipo === 'todos' ? todo : todo.filter((c) => c.tipo === tipo)
  return (
    <>
      <Cabecera alto={312}>
        <TituloDePagina titulo="Mundo">
          {esGM && <Boton onClick={() => setNueva(true)}>+ Nueva entrada</Boton>}
        </TituloDePagina>
        <Filtros
          nombre="Qué es"
          opciones={FILTROS}
          elegido={tipo}
          elige={(cual) => elige(cual === 'todos' ? '' : cual)}
        />
      </Cabecera>
      <div className="margen" style={{ paddingTop: 56 }}>
        {error && <NoCarga que="el mundo" reintenta={() => mutate()} />}
        {!data && !error && <Cargando filas={6} />}
        {data && !lista.length && <Vacio>Todavía no hay nada aquí.</Vacio>}
        <div className="fichas-de-mundo">
          {lista.map((c) => (
            <FichaDeMundo key={c.id} cosa={c} />
          ))}
        </div>
      </div>
      {nueva && (
        <EditarMundo
          orden={Math.max(0, ...todo.map((c) => c.orden)) + 1}
          cierra={() => setNueva(false)}
        />
      )}
    </>
  )
}
