import { activo, disponible } from '../../lib/calculadora/combate.ts'
import { claseDe } from '../../lib/calculadora/describir.ts'
import type { Modificador } from '../../lib/calculadora/tipos.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { FilaDeModificador } from './FilaDeModificador.tsx'
type Props = {
  c: Calculadora
  modo: 'ataque' | 'defensa'
  crea?: () => void
  abre?: (m: Modificador) => void
  verTodos: () => void
}
export function TusModificadores({ c, modo, crea, abre, verTodos }: Props) {
  const { mods, hoja } = c
  const defiende = (m: Modificador) => claseDe(m).defensa
  /** Los que tocan ataque y defensa cuentan en los dos cuando están encendidos */
  const suyo = (m: Modificador) => {
    const { dano, stats, rondas } = claseDe(m)
    if (rondas) return true
    return modo === 'defensa' ? defiende(m) : dano || stats || !defiende(m)
  }
  const encendidos = mods.filter((m) => activo(m) && disponible(m, hoja) && suyo(m))
  const fijados = mods.filter(
    (m) =>
      m.fijado &&
      !encendidos.includes(m) &&
      (claseDe(m).rondas || defiende(m) === (modo === 'defensa')),
  )
  const lista = (titulo: string, suyos: Modificador[]) =>
    suyos.length > 0 && (
      <Columna g={8}>
        <h3 className="t-dato suave">
          {titulo}, {suyos.length}
        </h3>
        <div>
          {suyos.map((m) => (
            <FilaDeModificador key={m.id} c={c} m={m} abre={abre && (() => abre(m))} />
          ))}
        </div>
      </Columna>
    )
  return (
    <Columna g={16}>
      <Fila reparte="space-between">
        <h2 className="t-subtitulo">Modificadores</h2>
        {crea && <Accion onClick={crea}>+ Crear</Accion>}
      </Fila>
      {lista('Encendidos', encendidos)}
      {lista('Fijados', fijados)}
      {mods.length > 0 ? (
        <Accion style={{ alignSelf: 'flex-start' }} onClick={verTodos}>
          {mods.length === 1
            ? 'Ver el modificador'
            : `Ver los ${mods.length} modificadores`}
        </Accion>
      ) : (
        <p className="suave">
          Todavía no hay ninguno. Aquí van los bonos que solo cuentan a ratos.
        </p>
      )}
    </Columna>
  )
}
