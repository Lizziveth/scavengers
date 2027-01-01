import { etiquetaDeFit, fitsLibres, todosLosLibres } from '../lib/hoja/fits.ts'
import { porFamilia } from '../lib/hoja/familias.ts'
import { useOrigenes } from '../lib/hoja/pedir.ts'
import { NOMBRES, type Hoja, type Sigla } from '../lib/hoja/tipos.ts'
import { numero } from '../lib/numeros.ts'
import { useQuien } from '../lib/quien.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { FilaDeFit, FitLibre } from '../piezas/FilaDeFit.tsx'
import { Grupo } from '../piezas/Grupo.tsx'
const COLUMNAS: Sigla[][] = [
  ['STR', 'AGI', 'DEX', 'CNS'],
  ['INT', 'LCK', 'CHR', 'SAB'],
]
const TIPO = { clase: 'Clase', raza: 'Raza', poder: 'Poder' }
type FitDeHoja = Hoja['fits'][number]
export type AlEditar = {
  /** Sin estadística, es un fit natural */
  elige?: (stat?: Sigla) => void
  cambia?: (fit: FitDeHoja) => void
  /** El GM pone uno de esa clase o raza */
  pon?: () => void
}
const cuantos = (n: number) => `${n} ${n === 1 ? 'fit' : 'fits'}`
/** "20, 200, 500" → 20. Los que no van por puntos, como Orbe, se quedan al final */
const pide = (f: FitDeHoja) => parseInt(f.requisito ?? '') || 9999
const deMenosAMas = (a: FitDeHoja, b: FitDeHoja) =>
  pide(a) - pide(b) || b.fit.id - a.fit.id
function Uno({ f, cambia }: { f: FitDeHoja } & AlEditar) {
  return (
    <FilaDeFit
      nombre={f.fit.nombre}
      efecto={f.efecto ?? f.fit.efecto}
      etiqueta={etiquetaDeFit(f)}
      peso={f.fit.tipo === 'natural' ? (f.fit.peso ?? '[n]') : undefined}
      a={`/mecanicas/fits?q=${encodeURIComponent(f.fit.nombre)}`}
      alPulsar={cambia && (() => cambia(f))}
    />
  )
}
export function Fits({ hoja, elige, cambia, pon }: { hoja: Hoja } & AlEditar) {
  const { esGM } = useQuien()
  const { data: origenes = [] } = useOrigenes()
  const deStat = hoja.fits.filter((f) => f.fit.tipo === 'estadistica')
  const naturales = hoja.fits.filter((f) => f.fit.tipo === 'natural')
  const puntos = naturales.reduce((suma, f) => suma + (f.fit.peso ?? 0), 0)
  const libres = todosLosLibres(hoja) * 100
  const familias = porFamilia(hoja, origenes, hoja.fits, (f) => f.fit.origen_id)
  return (
    <Columna g={40}>
      <Grupo
        abierto
        titulo="Fits de estadística"
        nota="Según tus puntos de nivel"
        recuento={
          cuantos(deStat.length) + (libres ? `, ${numero(libres)} puntos libres` : '')
        }
      >
        <div className="dos-columnas" style={{ paddingTop: 16 }}>
          {COLUMNAS.map((siglas) => (
            <Columna key={siglas[0]} g={32}>
              {siglas.map((s) => {
                const suyos = deStat.filter((f) => f.fit.stat === s).sort(deMenosAMas)
                const quedan = fitsLibres(hoja, s) * 100
                if (!suyos.length && quedan <= 0) return null
                return (
                  <section key={s}>
                    <Fila g={8} alinea="baseline" style={{ paddingBottom: 8 }}>
                      <h3 className="t-subtitulo laton">{s}</h3>
                      <span className="t-dato suave">{NOMBRES[s]}</span>
                    </Fila>
                    {suyos.map((f) => (
                      <Uno key={f.fit.id} f={f} cambia={cambia} />
                    ))}
                    {quedan > 0 && (
                      <FitLibre
                        texto={`Tienes ${quedan} puntos libres en ${s}.`}
                        elige={elige && (() => elige(s))}
                      />
                    )}
                    {quedan < 0 && (
                      <p className="error">
                        Faltan {-quedan} puntos en {s} para estos fits.
                      </p>
                    )}
                  </section>
                )
              })}
            </Columna>
          ))}
        </div>
      </Grupo>
      <Columna g={8}>
        {familias.map(({ origen, rotulo, lista }) => (
          <Grupo
            key={origen.id}
            titulo={rotulo}
            nota={TIPO[origen.tipo]}
            recuento={cuantos(lista.length)}
          >
            <div className="dos-columnas">
              {lista.map((f) => (
                <Uno key={f.fit.id} f={f} cambia={cambia} />
              ))}
            </div>
          </Grupo>
        ))}
        {esGM && pon && hoja.origenes.length > 0 && (
          <Accion onClick={pon}>+ Añadir fit de clase o raza</Accion>
        )}
        {(naturales.length > 0 || elige) && (
          <Grupo
            titulo="Naturales"
            recuento={`${cuantos(naturales.length)}${puntos ? `, ${puntos} de peso` : ''}`}
            abierto
          >
            <div className="dos-columnas">
              {naturales.map((f) => (
                <Uno key={f.fit.id} f={f} cambia={cambia} />
              ))}
            </div>
            {elige && <Accion onClick={() => elige()}>+ Añadir fit natural</Accion>}
          </Grupo>
        )}
      </Columna>
    </Columna>
  )
}
