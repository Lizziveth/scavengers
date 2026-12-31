import { ESCUDOS } from '../../lib/calculadora/tipos.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import {
  barraDe,
  CUALES,
  empezar,
  escudosDe,
  golpear,
  repartir,
} from '../../lib/calculadora/vida.ts'
import { numero } from '../../lib/numeros.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
export function AdondeVa({ c, golpe }: { c: Calculadora; golpe: number }) {
  const { hoja, combate, gasta } = c
  const { recibido = 0, curado = 0 } = hoja.recursos
  const escudos = escudosDe(hoja, combate)
  const { ahora } = barraDe(combate, 'vida')
  const { aLaVida } = repartir(hoja, combate, golpe)
  const queda = ahora - aLaVida
  const gastado = CUALES.some((e) => hoja.recursos.escudos?.[e]?.gastado)
  return (
    <section>
      <Fila reparte="space-between" alinea="baseline">
        <h2 className="t-subtitulo">Adónde va el golpe</h2>
        {recibido || curado || gastado ? (
          <Accion
            onClick={() =>
              gasta(empezar(hoja), 'Combate nuevo: escudos enteros y cuentas a 0')
            }
          >
            Empezar otro combate
          </Accion>
        ) : (
          <span className="t-dato suave">Primero gastan los escudos</span>
        )}
      </Fila>
      <div className="reservas">
        <Columna g={8}>
          {CUALES.map((cual) => (
            <Dato key={cual} nombre={ESCUDOS[cual]}>
              {numero(escudos[cual])}
            </Dato>
          ))}
          <Dato nombre="Recibido en el combate">{numero(recibido)}</Dato>
          <Dato nombre="Curado en el combate">{numero(curado)}</Dato>
        </Columna>
        <Columna g={12}>
          <Fila g={12} alinea="baseline">
            <span className="suave">{numero(ahora)}</span>
            <span className="suave">a</span>
            <span className="t-numero">{numero(queda)}</span>
          </Fila>
          <Boton
            tipo="primario"
            ancho
            disabled={Math.round(golpe) <= 0}
            onClick={() =>
              gasta(
                golpear(hoja, combate, golpe),
                aLaVida
                  ? `Vida, de ${numero(ahora)} a ${numero(queda)}`
                  : 'Los escudos han parado el golpe',
              )
            }
          >
            {aLaVida || !golpe
              ? `Restar ${numero(aLaVida)} de Vida`
              : `Gastar ${numero(golpe)} de escudo`}
          </Boton>
        </Columna>
      </div>
    </section>
  )
}
