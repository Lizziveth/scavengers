import { useDeferredValue, useMemo } from 'react'
import { coincide } from '../../lib/buscar.ts'
import { useBuscado, useDePocoEnPoco, useNota } from '../../lib/notas.ts'
import { useClasesYRazas, useHabilidadesDeWiki } from '../../lib/mecanicas/pedir.ts'
import type { HabilidadDeWiki } from '../../lib/mecanicas/tipos.ts'
import { TIPOS, type TipoDeHabilidad } from '../../lib/tipos.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { HabilidadDeLista } from '../../mecanicas/DeSuClase.tsx'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Fila } from '../../piezas/Caja.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { Gema } from '../../piezas/Rombo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import './HabilidadesDeWiki.css'
const ORDEN: TipoDeHabilidad[] = [
  ...(['dano', 'cura', 'buff'] as const),
  ...(['debuff', 'utilidad', 'pasiva'] as const),
]
const plural = (n: number) => (n === 1 ? '1 resultado' : `${n} resultados`)
/** Por tipo, en el orden de los filtros, y después por nombre */
const enOrden = (a: HabilidadDeWiki, b: HabilidadDeWiki) =>
  ORDEN.indexOf(a.tipo) - ORDEN.indexOf(b.tipo) ||
  a.nombre.localeCompare(b.nombre, 'es')
export default function HabilidadesDeWiki() {
  const { data: todas, error, mutate } = useHabilidadesDeWiki()
  const { data: origenes = [] } = useClasesYRazas()
  const [texto, setTexto] = useBuscado()
  const [tipo, eligeTipo] = useNota('tipo')
  const [de, eligeDe] = useNota('de')
  const buscado = useDeferredValue(texto.trim())
  const porId = new Map(origenes.map((o) => [o.id, o]))
  const conHabilidades = new Set(todas?.map((h) => h.origen_id))
  const opciones = origenes
    .filter((o) => conHabilidades.has(o.id))
    .sort((a, b) => a.nombre.localeCompare(b.nombre, 'es'))
    .map((o) => [o.slug, o.nombre] as const)
  const ordenadas = useMemo(() => todas?.toSorted(enOrden) ?? [], [todas])
  const lista = ordenadas.filter((h) => {
    const origen = porId.get(h.origen_id)
    if (tipo && h.tipo !== tipo) return false
    if (de && origen?.slug !== de) return false
    const donde = [
      h.nombre,
      h.nombre_en,
      h.efecto,
      h.formula,
      h.elemento,
      ...h.etiquetas,
    ]
    return !buscado || coincide(buscado, ...donde, origen?.nombre)
  })
  const { vistas, mas } = useDePocoEnPoco(lista, 40, `${buscado} ${tipo} ${de}`)
  return (
    <>
      <Cabecera alto={448}>
        <TituloDePagina
          titulo="Habilidades"
          recuento={todas && `${todas.length} entradas`}
        />
        <Busqueda
          valor={texto}
          cambia={setTexto}
          texto="Buscar por nombre, efecto o fórmula"
          grande={plural(lista.length)}
        />
        <Fila reparte="space-between" g={16} style={{ flexWrap: 'wrap' }}>
          <Fila g={8} role="group" aria-label="Tipo" style={{ flexWrap: 'wrap' }}>
            <Filtro activo={!tipo} alPulsar={() => eligeTipo('')}>
              Todos
            </Filtro>
            {ORDEN.map((t) => (
              <Filtro key={t} activo={tipo === t} alPulsar={() => eligeTipo(t)}>
                <span className="con-gema">
                  <Gema tipo={t} />
                  {TIPOS[t]}
                </span>
              </Filtro>
            ))}
          </Fila>
          <div className="selector-en-fila">
            <Selector
              etiqueta="Origen"
              vacio="Todas las clases y razas"
              opciones={opciones}
              value={de}
              onChange={(e) => eligeDe(e.target.value)}
            />
          </div>
        </Fila>
      </Cabecera>
      <div className="margen" style={{ paddingTop: 32 }}>
        {error && <NoCarga que="las habilidades" reintenta={() => mutate()} />}
        {!todas && !error && <Cargando filas={10} />}
        {todas && !lista.length && (
          <Vacio>
            {buscado ? `Ninguna habilidad tiene “${buscado}”.` : 'No hay ninguna así.'}
          </Vacio>
        )}
        {vistas.map((h) => (
          <HabilidadDeLista key={h.id} habilidad={h} origen={porId.get(h.origen_id)} />
        ))}
        {lista.length > 40 && (
          <CargarMas
            vistas={vistas.length}
            total={lista.length}
            que="habilidades"
            mas={mas}
          />
        )}
      </div>
    </>
  )
}
