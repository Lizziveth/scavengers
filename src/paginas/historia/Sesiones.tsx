import { useState } from 'react'
import { EditarSesion } from '../../historia/EditarSesion.tsx'
import { FilaDeSesion } from '../../historia/FilaDeSesion.tsx'
import { fechaLarga } from '../../lib/fecha.ts'
import { usePortada, useSesiones } from '../../lib/historia/pedir.ts'
import type { Sesion } from '../../lib/historia/tipos.ts'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import { useDePocoEnPoco } from '../../lib/notas.ts'
import { useQuien } from '../../lib/quien.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CargarMas } from '../../piezas/CargarMas.tsx'
import { EnlaceRosa } from '../../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../../piezas/EstadoDeLista.tsx'
import { Badge } from '../../piezas/Etiqueta.tsx'
import './Sesiones.css'
function Ultima({ sesion: s }: { sesion: Sesion }) {
  const { data: personajes = [] } = usePersonajes()
  const jugaron = s.participan.flatMap(
    (id) => personajes.find((p) => p.id === id) ?? [],
  )
  return (
    <article className="ultima-sesion">
      <Columna g={8} alinea="flex-start" className="numero-y-fecha">
        <span className="t-dato suave">Sesión</span>
        <span className="t-numero-grande">{s.numero}</span>
        <span className="t-dato suave">{fechaLarga(s.fecha)}</span>
        <Badge tono="acento">Más reciente</Badge>
      </Columna>
      <Columna g={16} llena alinea="flex-start">
        <h2 className="t-titulo-medio">{s.titulo}</h2>
        <p className="suave" style={{ maxWidth: 640 }}>
          {s.resumen ??
            `[Dos frases con lo que pasó: a quién encontraron, qué decidieron y qué
quedó pendiente.]`}
        </p>
        <Fila g={8} style={{ flexWrap: 'wrap' }}>
          {jugaron.map((p) => (
            <Badge key={p.id}>{p.nombre}</Badge>
          ))}
        </Fila>
        <EnlaceRosa to={`/historia/sesiones/${s.numero}`}>Leer la sesión</EnlaceRosa>
      </Columna>
    </article>
  )
}
export default function Sesiones() {
  const { esGM } = useQuien()
  const { texto, dibujos } = usePortada('portada-sesiones')
  const { data: sesiones, error, mutate } = useSesiones()
  const [nueva, setNueva] = useState(false)
  const [ultima, ...anteriores] = sesiones ?? []
  const { vistas, mas } = useDePocoEnPoco(anteriores, 20)
  return (
    <>
      <title>Sesiones, Scavengers</title>
      {dibujos[0] && (
        <div className="dibujo-del-grupo">
          <img src={dibujos[0]} alt="" />
          <i className="fundido-izquierda" />
          <i className="fundido-abajo" />
        </div>
      )}
      <header className="margen portada-de-sesiones">
        <h1 className="t-titulo">Sesiones</h1>
        <p className="t-lore">{texto}</p>
        {esGM && <Boton onClick={() => setNueva(true)}>+ Nueva sesión</Boton>}
      </header>
      <div className="margen" style={{ paddingTop: 56 }}>
        {error && <NoCarga que="las sesiones" reintenta={() => mutate()} />}
        {!sesiones && !error && <Cargando filas={5} />}
        {sesiones && !ultima && <Vacio>Todavía no se ha contado ninguna.</Vacio>}
        {ultima && <Ultima sesion={ultima} />}
        {vistas.map((s) => (
          <FilaDeSesion key={s.id} sesion={s} />
        ))}
        {anteriores.length > 20 && (
          <CargarMas
            vistas={vistas.length}
            total={anteriores.length}
            que="sesiones"
            mas={mas}
          />
        )}
      </div>
      {nueva && <EditarSesion cierra={() => setNueva(false)} />}
    </>
  )
}
