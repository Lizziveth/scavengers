import { Link } from 'react-router'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { haceArbol } from '../../lib/mecanicas/arbol.ts'
import { claseDe } from '../../lib/mecanicas/origenes.ts'
import { useClasesYRazas, usePaginas } from '../../lib/mecanicas/pedir.ts'
import { usePonImagen } from '../../lib/mecanicas/ponImagen.ts'
import type { OrigenEntero } from '../../lib/mecanicas/tipos.ts'
import { useQuien } from '../../lib/quien.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Imagen } from '../../mecanicas/Imagen.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { EnlaceBoton } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import './Clases.css'
type PropsTarjeta = { clase: OrigenEntero; todas: OrigenEntero[] }
function TarjetaDeClase({ clase: c, todas }: PropsTarjeta) {
  const ponImagen = usePonImagen('origenes')
  const { ramas, godlike } = haceArbol(c, todas)
  return (
    <article className={c.expandida ? 'tarjeta-de-clase propia' : 'tarjeta-de-clase'}>
      <Imagen
        imagen={c.imagen}
        estilo={{ width: 88, height: 112 }}
        sube={ponImagen?.(c.id)}
      />
      <Columna g={4} llena alinea="flex-start">
        <h3 className="t-subtitulo">
          <Link to={c.slug}>{c.nombre}</Link>
        </h3>
        <p className="suave resumen">{c.descripcion || '[descripción]'}</p>
        <span className="t-dato suave">
          {ramas === 1 && '1 rama evolutiva'}
          {ramas > 1 && `${ramas} ramas evolutivas`}
          {!ramas && '[n.º] ramas'}
        </span>
        {godlike && <Badge tono="godlike">Godlike</Badge>}
      </Columna>
    </article>
  )
}
type PropsGrupo = { titulo: string; nota: string; todas: OrigenEntero[] }
function Grupo({ titulo, nota, todas }: PropsGrupo) {
  const suyas = todas.filter(
    (c) => c.nivel === 0 && c.expandida === (titulo === 'Expandidas'),
  )
  return (
    <Columna g={32}>
      <Fila g={16} alinea="baseline">
        <h2 className="t-titulo-medio">{titulo}</h2>
        <span className="suave">
          {suyas.length}
          {nota}
        </span>
      </Fila>
      <div className="tarjetas-de-clase">
        {suyas.map((c) => (
          <TarjetaDeClase key={c.id} clase={c} todas={todas} />
        ))}
      </div>
    </Columna>
  )
}
function TuClase({ todas }: { todas: OrigenEntero[] }) {
  const { perfil } = useQuien()
  const { data: personajes = [] } = usePersonajes()
  const suya = claseDe(perfil?.id, personajes, todas)
  if (!suya) return null
  return (
    <Columna g={8} alinea="flex-start" style={{ paddingTop: 24 }}>
      <span className="t-dato suave">Tu clase</span>
      <b className="t-titulo-medio">{suya.nombre}</b>
      <EnlaceBoton to={suya.slug}>Ver {suya.nombre}</EnlaceBoton>
    </Columna>
  )
}
export default function Clases() {
  const { data, error, isLoading, mutate } = useClasesYRazas()
  const { data: portadas = [] } = usePaginas('portada')
  const portada = portadas.find((p) => p.slug === 'portada-clases')
  const [arma] = (portada?.niveles ?? []) as unknown as string[]
  const todas = (data ?? []).filter((o) => o.tipo === 'clase')
  const cuantas = todas.filter((c) => c.nivel === 0).length
  return (
    <>
      <Cabecera alto={512}>
        <div className="titulo-y-arma">
          <Columna g={16} alinea="flex-start">
            <TituloDePagina
              titulo="Clases"
              recuento={cuantas ? `${cuantas} entradas` : undefined}
            />
            <p className="t-lore" style={{ maxWidth: 520 }}>
              {portada?.contenido}
            </p>
            <TuClase todas={todas} />
          </Columna>
          <div className="nicho-del-arma f-nicho">
            {arma && <img src={arma} alt="" />}
          </div>
        </div>
      </Cabecera>
      <Columna g={72} className="margen" style={{ paddingTop: 72 }}>
        {error && <NoCarga que="las clases" reintenta={() => mutate()} />}
        {isLoading && <Cargando filas={6} />}
        {todas.length > 0 && (
          <>
            <Grupo titulo="Básicas" nota="" todas={todas} />
            <Grupo titulo="Expandidas" nota=", creadas por jugadores" todas={todas} />
          </>
        )}
      </Columna>
    </>
  )
}
