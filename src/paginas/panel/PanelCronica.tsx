import { useCronica } from '../../lib/cronica/pedir.ts'
import { siguienteVersion } from '../../lib/cronica/secciones.ts'
import { useNota } from '../../lib/notas.ts'
import { EditarEntrada } from '../../panel/EditarEntrada.tsx'
import { ListaDeEntradas } from '../../panel/ListaDeEntradas.tsx'
import { Cargando, NoCarga } from '../../piezas/EstadoDeLista.tsx'
export default function PanelCronica() {
  const { data, error, mutate } = useCronica()
  const [cual] = useNota('entrada')
  if (!data) {
    return (
      <div className="margen" style={{ paddingTop: 40 }}>
        {error ? (
          <NoCarga que="la Crónica" reintenta={() => mutate()} />
        ) : (
          <Cargando filas={6} />
        )}
      </div>
    )
  }
  // Sin decir cuál, se sigue con el último borrador
  const elegida = cual
    ? data.find((e) => String(e.id) === cual)
    : data.find((e) => !e.publicada)
  return (
    <>
      <EditarEntrada
        key={elegida?.id ?? 'nueva'}
        entrada={elegida}
        siguiente={siguienteVersion(data[0]?.version)}
      />
      <ListaDeEntradas entradas={data} />
    </>
  )
}
