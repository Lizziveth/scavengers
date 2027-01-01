import { useState } from 'react'
import { ELEMENTOS } from '../../lib/elementos.ts'
import { usePaginas } from '../../lib/mecanicas/pedir.ts'
import { useNota } from '../../lib/notas.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { FichaDeElemento } from '../../mecanicas/FichaDeElemento.tsx'
import { Fusiones } from '../../mecanicas/Fusiones.tsx'
import { Rueda } from '../../mecanicas/Rueda.tsx'
import { TablaDeElementos } from '../../mecanicas/TablaDeElementos.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { NoCarga } from '../../piezas/EstadoDeLista.tsx'
import './Elementos.css'
export default function Elementos() {
  const suyas = usePaginas('elemento')
  const fusiones = usePaginas('fusion')
  const [ver, elige] = useNota('ver')
  const [ataca, cambia] = useState(true)
  const elegido = ELEMENTOS.includes(ver) ? ver : 'fuego'
  const pagina = suyas.data?.find((p) => p.slug === `elemento-${elegido}`)
  return (
    <>
      <Cabecera alto={624}>
        <TituloDePagina titulo="Elementos" recuento={`${ELEMENTOS.length} elementos`} />
        <div className="rueda-y-ficha">
          <Rueda elegido={elegido} elige={elige} ataca={ataca} />
          <FichaDeElemento
            elegido={elegido}
            elige={elige}
            ataca={ataca}
            cambia={cambia}
            descripcion={pagina?.contenido}
          />
        </div>
      </Cabecera>
      <Columna g={64} className="margen" style={{ paddingTop: 64 }}>
        <Columna g={16}>
          <h2 className="t-titulo-medio">Todos contra todos</h2>
          <TablaDeElementos elegido={elegido} elige={elige} />
        </Columna>
        {fusiones.error && (
          <NoCarga que="las descripciones" reintenta={() => fusiones.mutate()} />
        )}
        <Fusiones paginas={fusiones.data ?? []} />
      </Columna>
    </>
  )
}
