import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { SIGLAS } from '../../lib/hoja/tipos.ts'
import { conSigno, numero } from '../../lib/numeros.ts'
import { Columna } from '../../piezas/Caja.tsx'
import { Stat } from '../Placa.tsx'
export function StatsEnCombate({ c }: { c: Calculadora }) {
  const { combate, hoja } = c
  const { valores, cambios } = combate
  const suelto = (nombre: string, texto: string, sube = 0) => (
    <span>
      {nombre} <b>{texto}</b>
      {sube !== 0 && <b className="t-dato-fuerte c-runa">{conSigno(sube)}</b>}
    </span>
  )
  return (
    <Columna g={16}>
      <h2 className="t-subtitulo">Stats en combate</h2>
      <div className="stats-en-combate">
        <div className="placa-stats">
          {SIGLAS.map((s) => (
            <Stat
              key={s}
              sigla={s}
              valor={numero(valores[s])}
              abajo={
                cambios[s] ? conSigno(cambios[s]) : `base ${hoja.stats[s]?.base ?? 0}`
              }
              sube={!!cambios[s]}
            />
          ))}
        </div>
        <div className="sueltas suave">
          {suelto('ASPD', numero(valores.ASPD), cambios.ASPD)}
          {suelto('Movimiento', numero(valores.MOV), cambios.MOV)}
          {suelto('Crítico', `${numero(combate.critico)} %`)}
          {suelto('Daño crítico', `× ${numero(combate.danoCritico, 2)}`)}
          {suelto('Multiplicador de dado', `× ${numero(combate.porDado)}`)}
        </div>
      </div>
    </Columna>
  )
}
