import { useState } from 'react'
import { useSWRConfig } from 'swr'
import { Signo } from '../cronica/Cambio.tsx'
import { useAvisar } from '../lib/avisos.ts'
import { useSinPublicar } from '../lib/cronica/pedir.ts'
import { haceCuanto } from '../lib/fecha.ts'
import { useDePocoEnPoco } from '../lib/notas.ts'
import { supabase } from '../lib/supabase.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { CargarMas } from '../piezas/CargarMas.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Vacio } from '../piezas/EstadoDeLista.tsx'
import './FilaDeMecanica.css'
type Orden = PromiseLike<{ error: unknown }>
/** Lo que se ha creado, cambiado o borrado desde la última entrada */
export function CambiosSinPublicar() {
  const { data: cambios = [] } = useSinPublicar()
  const { vistas, mas } = useDePocoEnPoco(cambios, 10)
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const [titulo, setTitulo] = useState('')
  const [descartando, setDescartando] = useState(false)
  async function haz(orden: Orden, texto: string) {
    const { error } = await orden
    if (error) avisar({ tipo: 'mal', texto: 'No se ha podido. Vuelve a intentarlo' })
    else avisar({ tipo: 'bien', texto })
    await mutate(() => true)
  }
  const quita = (id: number, nombre: string) =>
    haz(
      supabase.from('cambios').delete().eq('id', id),
      `${nombre} no saldrá en la Crónica`,
    )
  const publica = async () => {
    await haz(
      supabase.rpc('publica_cambios', { su_titulo: titulo }),
      'Publicado en la Crónica',
    )
    setTitulo('')
  }
  return (
    <Columna g={16}>
      <Columna g={4}>
        <h2 className="t-titulo-medio">Cambios sin publicar</h2>
        <p className="suave">
          Si no los publicas, salen solos en la Crónica a las 4 de la madrugada.
        </p>
      </Columna>
      {!cambios.length && <Vacio>No ha cambiado nada desde la última entrada.</Vacio>}
      <div>
        {vistas.map((c) => (
          <div key={c.id} className="fila-mecanica">
            <span className="nombre t-boton">
              <Signo tipo={c.tipo} />
              {c.nombre}
            </span>
            <span className="de suave">{c.seccion}</span>
            <span className="cambio suave">
              {c.quien ? `${c.quien.nombre}, ` : ''}
              {haceCuanto(c.cuando)}
            </span>
            <Accion onClick={() => quita(c.id, c.nombre)}>
              Quitar<span className="solo-lector"> {c.nombre}</span>
            </Accion>
          </div>
        ))}
      </div>
      <CargarMas
        vistas={vistas.length}
        total={cambios.length}
        que="cambios"
        mas={mas}
      />
      {cambios.length > 0 && (
        <Fila g={16} alinea="flex-end" style={{ flexWrap: 'wrap' }}>
          <div style={{ flex: '0 1 416px' }}>
            <CampoTexto
              etiqueta="Título, si quieres poner el tuyo"
              value={titulo}
              onChange={(e) => setTitulo(e.target.value)}
            />
          </div>
          <Boton tipo="primario" onClick={publica}>
            Publicar ahora
          </Boton>
          <Boton onClick={() => setDescartando(true)}>Descartar todos</Boton>
        </Fila>
      )}
      {descartando && (
        <Confirmar
          titulo="Descartar los cambios"
          texto="No saldrán en la Crónica. Lo que has cambiado en la web sigue igual."
          boton="Descartar todos"
          confirma={() =>
            haz(supabase.from('cambios').delete().gt('id', 0), 'Cambios descartados')
          }
          cierra={() => setDescartando(false)}
        />
      )}
    </Columna>
  )
}
