import { useState } from 'react'
import { coincide } from '../../lib/buscar.ts'
import { claseDe } from '../../lib/calculadora/describir.ts'
import type { Modificador } from '../../lib/calculadora/tipos.ts'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Busqueda } from '../../piezas/Busqueda.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
import { Grupo } from '../../piezas/Grupo.tsx'
import { Panel } from '../../piezas/Panel.tsx'
import { FilaDeModificador } from '../calculadora/FilaDeModificador.tsx'
const FILTROS = {
  todos: 'Todos',
  dano: 'Daño',
  defensa: 'Defensa',
  stats: 'Stats y tiradas',
  rondas: 'Por ronda',
  propios: 'Propios',
}
type Filtro = keyof typeof FILTROS
/** El orden de los grupos. Los demás van detrás, según se crearon */
const PRIMEROS = ['Propios', 'Equipo']
type Props = {
  c: Calculadora
  cierra: () => void
  crea?: () => void
  abre?: (m: Modificador) => void
}
export function Modificadores({ c, cierra, crea, abre }: Props) {
  const [texto, setTexto] = useState('')
  const [filtro, setFiltro] = useState<Filtro>('todos')
  const pasa = (m: Modificador) => {
    if (filtro === 'todos') return true
    return filtro === 'propios' ? m.propio : claseDe(m)[filtro]
  }
  const vistos = c.mods.filter(
    (m) => pasa(m) && coincide(texto.trim(), m.nombre, m.detalle, m.origen),
  )
  const porEntrada = c.mods.toSorted((a, b) => a.id - b.id).map((m) => m.origen)
  const nombres = new Set([...PRIMEROS, ...porEntrada])
  const grupos = [...nombres]
    .map((nombre) => ({ nombre, lista: vistos.filter((m) => m.origen === nombre) }))
    .filter((g) => g.lista.length)
  const filtrado = !!texto.trim() || filtro !== 'todos'
  return (
    <Panel
      titulo="Modificadores"
      nota={String(c.mods.length)}
      cierra={cierra}
      ancho={560}
      pie={
        <Fila g={8} llena reparte="flex-end">
          <Boton onClick={cierra}>Cerrar</Boton>
          {crea && (
            <Boton tipo="primario" onClick={crea}>
              Crear modificador
            </Boton>
          )}
        </Fila>
      }
    >
      <Busqueda
        texto="Buscar modificador"
        valor={texto}
        cambia={setTexto}
        ancho={510}
      />
      <Filtros
        nombre="Qué tocan"
        opciones={FILTROS}
        elegido={filtro}
        elige={setFiltro}
      />
      <Columna g={8}>
        {grupos.map(({ nombre, lista }, i) => (
          <Grupo
            key={`${nombre} ${filtrado}`}
            fino
            titulo={nombre}
            recuento={String(lista.length)}
            abierto={filtrado || i < 3}
          >
            {lista.map((m) => (
              <FilaDeModificador
                key={m.id}
                entero
                c={c}
                m={m}
                abre={abre && (() => abre(m))}
              />
            ))}
          </Grupo>
        ))}
      </Columna>
      {!vistos.length && <Vacio>Ningún modificador cumple esa búsqueda.</Vacio>}
    </Panel>
  )
}
