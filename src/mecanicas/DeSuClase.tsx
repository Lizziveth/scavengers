import { useState } from 'react'
import { Link } from 'react-router'
import type { DatoSuelto } from '../lib/hoja/habilidades.ts'
import { useCreadaEn } from '../lib/hoja/lista.ts'
import { useDePocoEnPoco } from '../lib/notas.ts'
import { useFitsDeWiki, useHabilidadesDeWiki } from '../lib/mecanicas/pedir.ts'
import type { HabilidadDeWiki, OrigenEntero } from '../lib/mecanicas/tipos.ts'
import { rutaDeOrigen } from '../lib/mecanicas/ruta.ts'
import { sinMarcas } from '../lib/texto.ts'
import { Columna } from '../piezas/Caja.tsx'
import { CargarMas } from '../piezas/CargarMas.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { FilaDeFit } from '../piezas/FilaDeFit.tsx'
import { FilaDeHabilidad, HabilidadAbierta } from '../piezas/Habilidad.tsx'
import './DeSuClase.css'
type PropsFila = { habilidad: HabilidadDeWiki; origen?: OrigenEntero }
/** Una habilidad de la wiki. Al pulsarla se abre ahí mismo */
export function HabilidadDeLista({ habilidad: h, origen }: PropsFila) {
  const [abierta, setAbierta] = useState(false)
  const autor = useCreadaEn(h.creada_en)
  const sueltos: DatoSuelto[] = [...h.datos]
  if (h.coste && !h.datos.some(([nombre]) => nombre === 'Gasta')) {
    sueltos.push(['Gasta', h.coste])
  }
  if (autor) sueltos.push(['De la hoja de', autor])
  const datos = {
    ...h,
    efecto: sinMarcas(h.efecto),
    pendiente: h.formula_estado === 'pendiente',
    datos: sueltos,
    /* En la wiki, `cambiada` es la fecha del último cambio */
    cambiada: false,
  }
  const enlace = origen && (
    <Link className="de-quien" to={rutaDeOrigen(origen)}>
      {origen.nombre}
    </Link>
  )
  if (abierta) {
    return (
      <div className="con-origen">
        <HabilidadAbierta {...datos} cierra={() => setAbierta(false)} />
      </div>
    )
  }
  return (
    <div className={origen ? 'con-origen' : undefined}>
      <FilaDeHabilidad
        {...datos}
        formula={h.formula ?? (datos.pendiente ? null : '—')}
        abre={() => setAbierta(true)}
      />
      {enlace}
    </div>
  )
}
type Props = {
  id: number
  nombre: string
  /** Los fits a la izquierda y las habilidades a la derecha */
  enDos?: boolean
}
/** Fits, habilidades y características de una clase o una raza */
export function DeSuClase({ id, nombre, enDos }: Props) {
  const { data: todosLosFits } = useFitsDeWiki()
  const { data: todas } = useHabilidadesDeWiki()
  const fits = todosLosFits?.filter((f) => f.origen_id === id) ?? []
  const lista = todas?.filter((h) => h.origen_id === id) ?? []
  const { vistas, mas } = useDePocoEnPoco(lista, 20)
  return (
    <Columna g={24}>
      <h2 className="t-titulo-medio">Fits, habilidades y características</h2>
      <div className={enDos ? 'de-su-clase en-dos' : 'de-su-clase'}>
        <div>
          {fits.map((f) => (
            <FilaDeFit
              key={f.id}
              nombre={f.nombre}
              efecto={sinMarcas(f.efecto) || '[efecto del fit]'}
              a={`/mecanicas/fits?${new URLSearchParams({ q: f.nombre })}`}
            />
          ))}
          {todosLosFits && !fits.length && (
            <FilaDeFit
              nombre={`[Fit de ${nombre}]`}
              efecto="[efecto del fit]"
              a="/mecanicas/fits"
            />
          )}
        </div>
        <div>
          {vistas.map((h) => (
            <HabilidadDeLista key={h.id} habilidad={h} />
          ))}
          {lista.length > 20 && (
            <CargarMas
              vistas={vistas.length}
              total={lista.length}
              que="habilidades"
              mas={mas}
            />
          )}
          {todas && !lista.length && (
            <div className="fila-habilidad por-escribir">
              <span className="tipo t-dato suave">[tipo]</span>
              <span className="nombre">[Habilidad de {nombre}]</span>
              <span className="efecto">[efecto de la habilidad]</span>
              <Badge>[fórmula]</Badge>
            </div>
          )}
        </div>
      </div>
    </Columna>
  )
}
