import { useEffect } from 'react'
import { Outlet, useParams } from 'react-router'
import { useHoja } from '../lib/hoja/pedir.ts'
import { recuerda } from '../lib/recientes.ts'
import { Pestanas } from '../marco/Pestanas.tsx'
import NoExiste from '../paginas/NoExiste.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import './Hoja.css'
const PESTANAS = [
  ['', 'Básico'],
  ['/inventario', 'Inventario'],
  ['/habilidades', 'Habilidades'],
  ['/calculadora', 'Calculadora'],
  ['/historia', 'Historia'],
  ['/social', 'Social'],
  ['/notas', 'Notas'],
] as const
export default function MarcoDeHoja() {
  const { slug = '' } = useParams()
  const { data: hoja, error, isLoading, mutate } = useHoja(slug)
  const existe = !!hoja
  useEffect(() => {
    if (existe) recuerda(slug)
  }, [existe, slug])
  if (!isLoading && !error && !hoja) return <NoExiste />
  return (
    <>
      <Pestanas
        nombre="Pestañas de la hoja"
        pestanas={PESTANAS.map(([ruta, texto]) => [
          `/personajes/${slug}${ruta}`,
          texto,
        ])}
      />
      {hoja ? (
        <Outlet context={hoja} />
      ) : (
        <div className="margen" style={{ paddingTop: 48 }}>
          <div
            className="fondo-escenario f-escenario"
            style={{ bottom: 'auto', height: 360 }}
          />
          {error ? (
            <NoCarga que="los datos de la hoja" reintenta={() => mutate()} />
          ) : (
            <Cargando filas={8} />
          )}
        </div>
      )}
    </>
  )
}
