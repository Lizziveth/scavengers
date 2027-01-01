import { useCronica } from '../../lib/cronica/pedir.ts'
import { useNota } from '../../lib/notas.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { CambiosSinPublicar } from '../../panel/CambiosSinPublicar.tsx'
import { EditarEntrada } from '../../panel/EditarEntrada.tsx'
import { ListaDeEntradas } from '../../panel/ListaDeEntradas.tsx'
import { EnlaceBoton } from '../../piezas/Enlace.tsx'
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
  if (cual) {
    const elegida = data.find((e) => String(e.id) === cual)
    return <EditarEntrada key={elegida?.id ?? 'nueva'} entrada={elegida} />
  }
  return (
    <>
      <Cabecera alto={280}>
        <TituloDePagina titulo="Crónica">
          <EnlaceBoton tipo="primario" to="/panel?entrada=nueva">
            + Nueva entrada
          </EnlaceBoton>
        </TituloDePagina>
      </Cabecera>
      <div className="margen" style={{ paddingTop: 56 }}>
        <CambiosSinPublicar />
      </div>
      <ListaDeEntradas entradas={data} />
    </>
  )
}
