import { useState } from 'react'
import { useSearchParams } from 'react-router'
import { Armas } from '../hoja/calculadora/Armas.tsx'
import { Defensa, GolpeRecibido } from '../hoja/calculadora/Defensa.tsx'
import { Elegida } from '../hoja/calculadora/Elegida.tsx'
import { Modo } from '../hoja/calculadora/Modo.tsx'
import { StatsEnCombate } from '../hoja/calculadora/StatsEnCombate.tsx'
import { TablaDeHabilidades } from '../hoja/calculadora/TablaDeHabilidades.tsx'
import { TusModificadores } from '../hoja/calculadora/TusModificadores.tsx'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { EditarHabilidad } from '../hoja/ventanas/EditarHabilidad.tsx'
import { EditarDefensa } from '../hoja/ventanas/EditarDefensa.tsx'
import { EditarModificador } from '../hoja/ventanas/EditarModificador.tsx'
import { EquipoPuesto } from '../hoja/ventanas/EquipoPuesto.tsx'
import { Modificadores } from '../hoja/ventanas/Modificadores.tsx'
import { useTipos } from '../lib/calculadora/nuevosTipos.ts'
import type { Modificador } from '../lib/calculadora/tipos.ts'
import { useEstrecha } from '../lib/ancho.ts'
import { useCalculadora } from '../lib/calculadora/useCalculadora.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { agrupar } from '../lib/hoja/habilidades.ts'
import { useOrigenes, useSusHabilidades } from '../lib/hoja/pedir.ts'
import { Columna } from '../piezas/Caja.tsx'
import { EnlaceRosa } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
type Abierta =
  | { que: 'equipo' }
  | { que: 'habilidad' }
  | { que: 'defensa' }
  | { que: 'todos' }
  | { que: 'modificador'; m?: Modificador }

export default function Calculadora() {
  useTipos()
  const hoja = useHojaActual()
  const c = useCalculadora(hoja)
  const [notas] = useSearchParams()
  const estrecha = useEstrecha()
  const modo = notas.get('modo') === 'defensa' ? 'defensa' : 'ataque'
  const { data: origenes = [] } = useOrigenes()
  const { data: habilidades = [], mutate } = useSusHabilidades(hoja)
  const [abierta, setAbierta] = useState<Abierta | null>(null)
  const cierra = () => setAbierta(null)
  /** Crear y editar, solo quien puede guardar */
  const edita = c.puede
    ? {
        crea: () => setAbierta({ que: 'modificador' }),
        abre: (m: Modificador) => setAbierta({ que: 'modificador', m }),
      }
    : {}
  /** A la izquierda en escritorio. En tableta y móvil, debajo de lo que calculas */
  const loQueCambia = (
    <Columna key="cambia" g={40}>
      <Armas
        c={c}
        conDano={modo === 'ataque'}
        abre={() => setAbierta({ que: 'equipo' })}
      />
      <TusModificadores
        c={c}
        modo={modo}
        verTodos={() => setAbierta({ que: 'todos' })}
        {...edita}
      />
    </Columna>
  )

  return (
    <div className="margen">
      <title>{`${hoja.nombre}, calculadora, Scavengers`}</title>
      <div className="zona-de-calculo">
        <div className="fondo-escenario f-escenario" />
        <CabeceraCompacta hoja={hoja} fondo={null} />
        <Modo c={c} modo={modo} />
        {modo === 'defensa' && <GolpeRecibido c={c} />}
        {modo === 'ataque' && c.elegida && <Elegida c={c} x={c.elegida} />}
        {modo === 'ataque' && !c.elegida && (
          <div className="sin-elegir">
            {c.error && <NoCarga que="las habilidades" reintenta={() => mutate()} />}
            {c.cargando && <Cargando filas={6} />}
            {!c.error && !c.cargando && (
              <Vacio>
                Ninguna habilidad de esta hoja tiene fórmula todavía. Escríbelas en{' '}
                <EnlaceRosa to={`/personajes/${hoja.slug}/habilidades`}>
                  Habilidades
                </EnlaceRosa>
                .
              </Vacio>
            )}
          </div>
        )}
      </div>
      <section className="placa resultados f-superficie" aria-label="Resultados">
        <div className="dos-partes">
          {!estrecha && loQueCambia}
          {modo === 'defensa' ? (
            <Defensa
              c={c}
              edita={c.puede ? () => setAbierta({ que: 'defensa' }) : undefined}
            />
          ) : (
            <TablaDeHabilidades
              c={c}
              anade={c.puede ? () => setAbierta({ que: 'habilidad' }) : undefined}
            />
          )}
          {estrecha && loQueCambia}
        </div>
        {modo === 'ataque' && <StatsEnCombate c={c} />}
      </section>
      {abierta?.que === 'equipo' && <EquipoPuesto hoja={hoja} cierra={cierra} />}
      {abierta?.que === 'defensa' && <EditarDefensa c={c} cierra={cierra} />}
      {abierta?.que === 'todos' && <Modificadores c={c} cierra={cierra} {...edita} />}
      {abierta?.que === 'modificador' && (
        <EditarModificador c={c} m={abierta.m} cierra={cierra} />
      )}

      {abierta?.que === 'habilidad' && (
        <EditarHabilidad
          hoja={hoja}
          familias={agrupar(hoja, origenes, habilidades)}
          cierra={cierra}
        />
      )}
    </div>
  )
}
