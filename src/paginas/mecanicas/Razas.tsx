import { useState } from 'react'
import { Link } from 'react-router'
import { Retrato } from '../../hoja/Retrato.tsx'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import { cuantasTiene } from '../../lib/mecanicas/raza.ts'
import type { OrigenEntero } from '../../lib/mecanicas/tipos.ts'
import { useDePocoEnPoco } from '../../lib/notas.ts'
import { sinMarcas } from '../../lib/texto.ts'
import { Escenario, TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import './Razas.css'
/** El retrato de la raza señalada: su personaje, si tiene uno, o su imagen */
function RazaSenalada({ raza }: { raza: OrigenEntero }) {
  const { data: personajes = [] } = usePersonajes()
  const quien = personajes.find((p) => p.slug === raza.ficha.personaje)
  return (
    <figure className="raza-senalada">
      <Retrato
        imagen={quien?.imagen ?? raza.imagen}
        nombre=""
        ancho={363}
        alto={496}
        vacio="Sin imagen"
      />
      <figcaption className="t-dato suave">
        {raza.nombre}
        {quien && `, con ${quien.nombre}`}
      </figcaption>
    </figure>
  )
}
export default function Razas() {
  const { data, error, isLoading, mutate } = useClasesYRazas()
  const [sobre, setSobre] = useState('')
  const razas = (data ?? []).filter((o) => o.tipo === 'raza')
  const { vistas, mas } = useDePocoEnPoco(razas, 20)
  const conImagen = razas.filter((r) => r.imagen || r.ficha.personaje)
  const senalada = conImagen.find((r) => r.slug === sobre) ?? conImagen[0]
  return (
    <>
      <Escenario alto={304} />
      <div className="margen razas">
        <div className="lado-de-la-raza">
          {senalada && <RazaSenalada raza={senalada} />}
        </div>
        <div>
          <TituloDePagina
            titulo="Razas"
            recuento={razas.length ? `${razas.length} entradas` : undefined}
          />
          <div className="lista-de-razas">
            {error && <NoCarga que="las razas" reintenta={() => mutate()} />}
            {isLoading && <Cargando filas={6} />}
            {data && !razas.length && <Vacio>Todavía no hay ninguna raza.</Vacio>}
            {vistas.map((r) => (
              <Link
                key={r.id}
                to={r.slug}
                className="fila-de-estado de-raza"
                onPointerEnter={() => setSobre(r.slug)}
                onFocus={() => setSobre(r.slug)}
              >
                <b className="t-subtitulo">{r.nombre}</b>
                <span className="efecto">
                  {sinMarcas(r.descripcion ?? '') || '[descripción de la raza]'}
                </span>
                <span className="niveles t-dato">{cuantasTiene(r.ficha)}</span>
              </Link>
            ))}
            <CargarMas
              vistas={vistas.length}
              total={razas.length}
              que="razas"
              mas={mas}
            />
          </div>
        </div>
      </div>
    </>
  )
}
