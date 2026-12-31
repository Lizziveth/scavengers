import { useParams } from 'react-router'
import {
  useClasesYRazas,
  usePaginas,
  useRamasOcultas,
} from '../../lib/mecanicas/pedir.ts'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
import { ClaseBase } from '../../mecanicas/ClaseBase.tsx'
import { Evolucion } from '../../mecanicas/Evolucion.tsx'
import NoExiste from '../NoExiste.tsx'
/** Lo que pide cada nivel, sacado de la regla Evolución de clase */
function useLoQuePiden() {
  const { data: reglas = [] } = usePaginas('regla')
  const niveles = reglas.find((r) => r.slug === 'evolucion-de-clase')?.niveles ?? []
  return Object.fromEntries(niveles.map((n) => [n.nombre, n.pide ?? []]))
}
export default function Clase() {
  const { slug } = useParams()
  const { data: origenes, error, mutate } = useClasesYRazas()
  const { data: ocultas = [] } = useRamasOcultas()
  const piden = useLoQuePiden()
  const clases = origenes?.filter((o) => o.tipo === 'clase')
  const clase = clases?.find((o) => o.slug === slug)
  if (clases && !clase) return <NoExiste />
  if (!clases || !clase) {
    return (
      <Cabecera alto={520} arriba={24}>
        {error ? (
          <NoCarga que="las clases" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </Cabecera>
    )
  }
  // El GM ya recibe las secretas con su nombre: no hay que añadirlas otra vez
  const secretas = ocultas.filter((r) => !clases.some((c) => c.id === r.id))
  const datos = { clase, ramas: [...clases, ...secretas], piden }
  if (clase.nivel > 0) return <Evolucion {...datos} clases={clases} />
  return <ClaseBase {...datos} />
}
