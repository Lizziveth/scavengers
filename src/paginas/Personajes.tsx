import { useState } from 'react'
import { useSearchParams } from 'react-router'
import { TarjetaDePersonaje } from '../hoja/TarjetaDePersonaje.tsx'
import { NuevoPersonaje } from '../hoja/ventanas/NuevoPersonaje.tsx'
import { Retrato } from '../hoja/Retrato.tsx'
import { usePersonajes, type EnLista } from '../lib/hoja/lista.ts'
import { maximo } from '../lib/hoja/stats.ts'
import { useQuien } from '../lib/quien.ts'
import { TituloDePagina } from '../marco/TituloDePagina.tsx'
import { Barra } from '../piezas/Barra.tsx'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
import { Selector } from '../piezas/Selector.tsx'
import './Personajes.css'
const ESTADOS = [
  ['', 'Activos'],
  ['retirados', 'Retirados'],
  ['todos', 'Todos'],
] as const
const sinRepetir = (lista: string[]) => [...new Set(lista)].sort()
const origenesDe = (p: EnLista, tipo: string) =>
  p.origenes.filter((o) => o.origen.tipo === tipo).map((o) => o.origen.nombre)
const jugadorDe = (p: EnLista) =>
  p.es_npc ? 'NPC' : (p.perfil?.nombre ?? 'Sin jugador')
function Mio({ p }: { p: EnLista }) {
  const { vida, sp } = p.recursos
  return (
    <div className="mio">
      <Fila g={24} llena>
        <Retrato imagen={p.imagen} nombre="" ancho={112} alto={152} />
        <Columna>
          <h3 className="t-subtitulo">{p.nombre}</h3>
          <p className="suave">
            {p.titulo ? `${p.titulo}, nivel ${p.nivel}` : `Nivel ${p.nivel}`}
          </p>
        </Columna>
      </Fila>
      <div style={{ width: 248 }}>
        <Barra
          tamano="fina"
          tipo="vida"
          nombre="Vida"
          ahora={vida?.ahora ?? 0}
          max={maximo(p, 'vida')}
        />
      </div>
      <div style={{ width: 184 }}>
        <Barra
          tamano="fina"
          tipo="sp"
          nombre={sp?.nombre ?? 'SP'}
          ahora={sp?.ahora ?? 0}
          max={maximo(p, 'sp')}
        />
      </div>
      <EnlaceBoton to={`/personajes/${p.slug}`}>Abrir hoja</EnlaceBoton>
    </div>
  )
}
export default function Personajes() {
  const { data: todos, error, mutate } = usePersonajes()
  const { perfil } = useQuien()
  const [creando, setCreando] = useState(false)
  const [filtros, setFiltros] = useSearchParams()
  const f = (clave: string) => filtros.get(clave) ?? ''
  const pone = (clave: string, valor: string) =>
    setFiltros(
      (antes) => {
        if (valor) antes.set(clave, valor)
        else antes.delete(clave)
        return antes
      },
      { replace: true },
    )
  const lista = todos ?? []
  const mios = lista.filter((p) => perfil && p.dueno === perfil.id)
  const vistos = lista.filter(
    (p) =>
      (!f('jugador') || jugadorDe(p) === f('jugador')) &&
      (!f('clase') || origenesDe(p, 'clase').includes(f('clase'))) &&
      (!f('raza') || origenesDe(p, 'raza').includes(f('raza'))) &&
      (f('estado') === 'todos' ||
        !!p.ajustes.retirado === (f('estado') === 'retirados')),
  )
  const filtro = (
    clave: string,
    etiqueta: string,
    vacio: string,
    opciones: string[],
  ) => (
    <Selector
      etiqueta={etiqueta}
      vacio={vacio}
      opciones={sinRepetir(opciones)}
      value={f(clave)}
      onChange={(e) => pone(clave, e.target.value)}
    />
  )
  return (
    <Columna g={40} className="margen" style={{ paddingTop: 56 }}>
      <TituloDePagina titulo="Personajes">
        {perfil?.activo && (
          <Boton tipo="primario" onClick={() => setCreando(true)}>
            + Nuevo personaje
          </Boton>
        )}
      </TituloDePagina>
      {mios.length > 0 && (
        <section className="mis-personajes f-superficie">
          <h2 className="t-subtitulo">Mis personajes</h2>
          <div style={{ flex: 1 }}>
            {mios.map((p) => (
              <Mio key={p.id} p={p} />
            ))}
          </div>
        </section>
      )}
      <Columna g={40} style={{ paddingTop: 32 }}>
        <Fila
          g={24}
          reparte="space-between"
          alinea="flex-end"
          style={{ flexWrap: 'wrap' }}
        >
          <Fila g={16} alinea="baseline">
            <h2 className="t-titulo-medio">Todos los personajes</h2>
            {todos && <span className="suave">{vistos.length}</span>}
          </Fila>
          <div className="filtros">
            {filtro('jugador', 'Jugador', 'Todos', lista.map(jugadorDe))}
            {filtro(
              'clase',
              'Clase',
              'Todas',
              lista.flatMap((p) => origenesDe(p, 'clase')),
            )}
            {filtro(
              'raza',
              'Raza',
              'Todas',
              lista.flatMap((p) => origenesDe(p, 'raza')),
            )}
            <Selector
              etiqueta="Estado"
              opciones={ESTADOS}
              value={f('estado')}
              onChange={(e) => pone('estado', e.target.value)}
            />
          </div>
        </Fila>
        {error && <NoCarga que="los personajes" reintenta={() => mutate()} />}
        {!todos && !error && <Cargando filas={6} />}
        {todos && !vistos.length && (
          <Vacio>
            {lista.length
              ? 'Nadie del grupo cumple esos filtros.'
              : 'Todavía no hay personajes. El primero puede ser el tuyo.'}
          </Vacio>
        )}
        <div className="galeria">
          {[0, 1, 2, 3].map((columna) => (
            <div key={columna}>
              {vistos
                .filter((_, i) => i % 4 === columna)
                .map((p) => (
                  <TarjetaDePersonaje key={p.id} p={p} />
                ))}
            </div>
          ))}
        </div>
      </Columna>
      {creando && <NuevoPersonaje cierra={() => setCreando(false)} />}
    </Columna>
  )
}
