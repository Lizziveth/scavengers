import { useState } from 'react'
import { Anteriores } from '../cronica/Anteriores.tsx'
import { EntradaGrande } from '../cronica/EntradaGrande.tsx'
import { Retrato } from '../hoja/Retrato.tsx'
import { publicadas, useCronica } from '../lib/cronica/pedir.ts'
import { usePortada } from '../lib/historia/pedir.ts'
import { usePersonajes, type EnLista } from '../lib/hoja/lista.ts'
import { maximo } from '../lib/hoja/stats.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { usePaginas } from '../lib/mecanicas/pedir.ts'
import { useQuien } from '../lib/quien.ts'
import { Acceso } from '../marco/Acceso.tsx'
import { Escenario } from '../marco/TituloDePagina.tsx'
import { Barra } from '../piezas/Barra.tsx'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton, EnlaceRosa } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
import { Texto } from '../piezas/Texto.tsx'
import './Inicio.css'

function TuPersonaje({ personaje: p }: { personaje: EnLista }) {
  const { vida, sp } = p.recursos
  // La lista trae lo justo para calcular la Vida, equipo incluido
  const hoja = p as unknown as Hoja
  return (
    <Columna g={16}>
      <h2 className="t-subtitulo">Tu personaje</h2>
      <Fila g={24} alinea="flex-end">
        <Retrato imagen={p.imagen} nombre="" ancho={112} alto={152} />
        <Columna g={8} llena>
          <Columna>
            <b className="t-boton">{p.nombre}</b>
            <span className="t-dato suave">
              {p.titulo ?? '[título]'}, nivel {p.nivel}
            </span>
          </Columna>
          <Barra
            tamano="mini"
            tipo="vida"
            nombre="Vida"
            ahora={vida?.ahora ?? 0}
            max={maximo(hoja, 'vida')}
          />
          <Barra
            tamano="mini"
            tipo="sp"
            nombre={sp?.nombre ?? 'SP'}
            ahora={sp?.ahora ?? 0}
            max={maximo(hoja, 'sp')}
          />
        </Columna>
      </Fila>
      <EnlaceBoton to={`/personajes/${p.slug}`} tipo="primario" ancho>
        Abrir tu hoja
      </EnlaceBoton>
    </Columna>
  )
}
/** Quien no ha entrado, o todavía no tiene personaje */
function SinPersonaje() {
  const { perfil, estado } = useQuien()
  const [entra, setEntra] = useState(false)
  if (estado === 'cargando') return null
  return (
    <Columna g={16} alinea="flex-start">
      <h2 className="t-subtitulo">{perfil ? `Hola, ${perfil.nombre}` : '¿Juegas?'}</h2>
      <p>
        {perfil
          ? 'Todavía no llevas a nadie. Crea tu personaje o pídele su hoja al GM.'
          : 'Entra con tu cuenta para abrir tu hoja. Para mirar no hace falta.'}
      </p>
      <Fila g={16}>
        {!perfil && (
          <Boton tipo="primario" onClick={() => setEntra(true)}>
            Entrar
          </Boton>
        )}
        <EnlaceBoton to="/personajes" tipo={perfil ? 'primario' : 'secundario'}>
          Ver personajes
        </EnlaceBoton>
      </Fila>
      {entra && <Acceso cierra={() => setEntra(false)} />}
    </Columna>
  )
}
export default function Inicio() {
  const { perfil, esGM } = useQuien()
  const { texto, dibujos } = usePortada('portada-inicio')
  const { data: portadas = [] } = usePaginas('portada')
  const { data: personajes = [] } = usePersonajes()
  const { data, error, mutate } = useCronica()
  const leyenda = portadas.find((p) => p.slug === 'portada-inicio')?.resumen
  const suyo = personajes.find((p) => perfil && p.dueno === perfil.id && !p.es_npc)
  const [ultima, ...anteriores] = publicadas(data)
  return (
    <>
      <title>Scavengers</title>
      <section className="portada">
        <Escenario alto={792} />
        <div className="margen">
          <p className="t-lore suave">Bienvenid@ a</p>
          <h1>Scavengers</h1>
          {dibujos[0] && <img src={dibujos[0]} alt="" fetchPriority="high" />}
          <div className="entradilla">
            <p className="t-lore">{texto}</p>
            {suyo ? <TuPersonaje personaje={suyo} /> : <SinPersonaje />}
          </div>
        </div>
      </section>
      <div className="cinta f-superficie">
        <p className="t-dato suave">
          <Texto>{leyenda ?? ''}</Texto>
        </p>
      </div>
      <section className="margen cronica-de-inicio">
        <Fila reparte="space-between" g={16}>
          <h2 className="t-titulo">Crónica</h2>
          {esGM && <EnlaceBoton to="/panel?entrada=nueva">+ Nueva entrada</EnlaceBoton>}
        </Fila>
        {error && <NoCarga que="la Crónica" reintenta={() => mutate()} />}
        {!data && !error && <Cargando filas={5} />}
        {data && !ultima && <Vacio>Todavía no ha cambiado nada.</Vacio>}
        {ultima && (
          <div className="entradas">
            <EntradaGrande entrada={ultima}>
              <EnlaceRosa to={`/cronica/${encodeURIComponent(ultima.version)}`}>
                Leer cambios completos
              </EnlaceRosa>
            </EntradaGrande>
            <Anteriores entradas={anteriores} />
          </div>
        )}
      </section>
    </>
  )
}
