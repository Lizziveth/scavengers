import { useEffect } from 'react'
import { useLocation } from 'react-router'
import { ABECEDARIO, enDos, porLetra } from '../../lib/mecanicas/letras.ts'
import { usePaginas } from '../../lib/mecanicas/pedir.ts'
import { TituloDePagina } from '../../marco/TituloDePagina.tsx'
import { Cabecera } from '../../mecanicas/Cabecera.tsx'
import { Columna } from '../../piezas/Caja.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Texto } from '../../piezas/Texto.tsx'
import './Glosario.css'
function Abecedario({ con }: { con: string[] }) {
  const ellas = con.includes('#') ? ['#', ...ABECEDARIO] : ABECEDARIO
  return (
    <nav className="abecedario" aria-label="Ir a una letra">
      {ellas.map((letra) =>
        con.includes(letra) ? (
          <a key={letra} href={`#letra-${letra}`}>
            {letra}
          </a>
        ) : (
          <span key={letra} aria-hidden="true">
            {letra}
          </span>
        ),
      )}
    </nav>
  )
}
export default function Glosario() {
  const { data = [], error, isLoading, mutate } = usePaginas('termino')
  const { hash } = useLocation()
  const letras = porLetra(data)
  // Los términos llegan después que la página: hay que ir a buscar el pedido
  useEffect(() => {
    if (hash && data.length) document.getElementById(hash.slice(1))?.scrollIntoView()
  }, [hash, data.length])
  return (
    <>
      <Cabecera alto={320}>
        <TituloDePagina
          titulo="Glosario"
          recuento={data.length ? `${data.length} términos` : undefined}
        />
        <Abecedario con={letras.map(([l]) => l)} />
      </Cabecera>
      <div className="margen terminos">
        {error && <NoCarga que="los términos" reintenta={() => mutate()} />}
        {isLoading && <Cargando filas={6} />}
        {!error && !isLoading && !data.length && (
          <Vacio>Todavía no hay ningún término.</Vacio>
        )}
        {enDos(letras).map((columna, i) => (
          <Columna key={i}>
            {columna.map(([letra, terminos]) => (
              <section key={letra} className="letra" id={`letra-${letra}`}>
                <h2 className="t-numero-pieza laton">{letra}</h2>
                <dl>
                  {terminos.map((t) => (
                    <div key={t.id} id={t.slug}>
                      <dt className="t-boton">{t.nombre}</dt>
                      <dd className="suave">
                        <Texto>{t.resumen || '[qué significa]'}</Texto>
                      </dd>
                    </div>
                  ))}
                </dl>
              </section>
            ))}
          </Columna>
        ))}
      </div>
    </>
  )
}
