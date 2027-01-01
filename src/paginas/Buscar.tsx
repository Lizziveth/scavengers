import { useDeferredValue } from 'react'
import { Link, Navigate } from 'react-router'
import { useBusqueda, useEntrada } from '../lib/mecanicas/pedir.ts'
import { rutaDe } from '../lib/mecanicas/ruta.ts'
import { CATEGORIAS, type Categoria, type Entrada } from '../lib/mecanicas/tipos.ts'
import { useBuscado, useDePocoEnPoco, useNota } from '../lib/notas.ts'
import { sinMarcas } from '../lib/texto.ts'
import { TIPOS, type TipoDeHabilidad } from '../lib/tipos.ts'
import { TituloDePagina } from '../marco/TituloDePagina.tsx'
import { Cabecera } from '../mecanicas/Cabecera.tsx'
import { Busqueda } from '../piezas/Busqueda.tsx'
import { CargarMas } from '../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
import { Chip } from '../piezas/Etiqueta.tsx'
import { Filtros } from '../piezas/Filtro.tsx'
import './mecanicas/Estados.css'
const QUE_ES: Record<Entrada['tipo'], string> = {
  regla: 'Reglas',
  clase: 'Clases',
  raza: 'Razas',
  elemento: 'Elementos',
  estado: 'Estados',
  habilidad: 'Habilidades',
  fit: 'Fits',
  objeto: 'Objetos',
  termino: 'Glosario',
  mundo: 'Mundo',
  personaje: 'Personajes',
  sesion: 'Sesiones',
}
/** La gema de un estado o una habilidad. Lo demás, su nombre a secas */
function Tipo({ entrada: e }: { entrada: Entrada }) {
  if (e.tipo === 'estado' && e.color) {
    const [texto, gema] = CATEGORIAS[e.color as Categoria]
    return <Chip tipo={gema} texto={texto} />
  }
  if (e.tipo === 'habilidad') {
    const tipo = e.color as TipoDeHabilidad
    return <Chip tipo={tipo} texto={TIPOS[tipo]} />
  }
  return <span className="t-dato suave">{QUE_ES[e.tipo]}</span>
}
function Resultado({ entrada: e }: { entrada: Entrada }) {
  return (
    <Link to={rutaDe(e)} className="fila-de-estado">
      <span className="nombre">
        <b className="t-boton">{e.nombre}</b>
        {e.nombre_en && <span className="t-dato suave">{e.nombre_en}</span>}
      </span>
      <span className="tipo">
        <Tipo entrada={e} />
      </span>
      <span className="efecto">{sinMarcas(e.resumen ?? '') || '[qué es]'}</span>
      <span className="niveles t-dato">{e.detalle}</span>
    </Link>
  )
}
export default function Buscar() {
  const [texto, setTexto] = useBuscado()
  const buscado = useDeferredValue(texto.trim())
  const [ve] = useNota('ve')
  const [que, elige] = useNota('que')
  const exacta = useEntrada(ve ? buscado : null)
  const { data = [], error, isLoading, mutate } = useBusqueda(buscado)
  const lista = que ? data.filter((e) => e.tipo === que) : data
  const { vistas, mas } = useDePocoEnPoco(lista, 20, `${buscado} ${que}`)
  const [directa] = exacta.data ?? []
  if (ve && directa) return <Navigate to={rutaDe(directa)} replace />
  const cuantas = (tipo: string) => data.filter((e) => e.tipo === tipo).length
  const opciones = Object.fromEntries([
    ['', 'Todo'],
    ...Object.entries(QUE_ES)
      .filter(([tipo]) => cuantas(tipo))
      .map(([tipo, nombre]) => [tipo, `${nombre}, ${cuantas(tipo)}`]),
  ])
  const resultados = data.length === 1 ? '1 resultado' : `${data.length} resultados`
  return (
    <>
      <Cabecera alto={384}>
        <TituloDePagina titulo="Buscar" />
        <Busqueda
          valor={texto}
          cambia={setTexto}
          texto="Buscar en la wiki"
          grande={isLoading ? 'Buscando…' : resultados}
        />
        {data.length > 0 && (
          <Filtros nombre="Qué buscar" {...{ opciones, elegido: que, elige }} />
        )}
      </Cabecera>
      <div className="margen" style={{ paddingTop: 32 }}>
        {error && <NoCarga que="los resultados" reintenta={() => mutate()} />}
        {isLoading && <Cargando filas={6} />}
        {!buscado && <Vacio>Escribe el nombre de algo, o una palabra suelta.</Vacio>}
        {buscado && !isLoading && !error && !data.length && (
          <Vacio>No hay nada con “{buscado}”. Prueba con menos letras.</Vacio>
        )}
        {vistas.map((e) => (
          <Resultado key={e.tipo + e.ruta} entrada={e} />
        ))}
        <CargarMas
          vistas={vistas.length}
          total={lista.length}
          que="resultados"
          mas={mas}
        />
      </div>
    </>
  )
}
