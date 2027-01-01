import { useState } from 'react'
import { useSearchParams } from 'react-router'
import { Apartado } from '../hoja/Apartado.tsx'
import { CabeceraCompacta } from '../hoja/CabeceraCompacta.tsx'
import { useEdicion } from '../lib/ancho.ts'
import { useAcciones } from '../lib/hoja/acciones.ts'
import { useHojaActual } from '../lib/hoja/actual.ts'
import { useGuardaSolo, type EstadoDeGuardado } from '../lib/hoja/guardaSolo.ts'
import { deClase, useTextos, type TextoDeHoja } from '../lib/hoja/textos.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { useQuien } from '../lib/quien.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import { EnlaceLateral } from '../piezas/Habilidad.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
import '../piezas/Papel.css'
import './Notas.css'
const DICE: Record<EstadoDeGuardado, string> = {
  '': 'Se guarda sola',
  pendiente: 'Guardando…',
  guardada: 'Guardada hace un momento',
  mal: 'No se ha guardado',
}
type Props = { hoja: Hoja; nota: TextoDeHoja; alBorrar: () => void }
/** La hoja en blanco. Con key={nota.id}, cada nota empieza de cero */
function NotaAbierta({ hoja, nota, alBorrar }: Props) {
  const { guardaNota, borraTexto } = useAcciones(hoja)
  const [titulo, setTitulo] = useState(nota.titulo)
  const [texto, setTexto] = useState(nota.contenido)
  const [borrando, setBorrando] = useState(false)
  const { estado, apunta, reintenta } = useGuardaSolo(
    (cambios: { titulo?: string; contenido?: string }) => guardaNota(nota.id, cambios),
  )
  // Si la cambias desde el móvil, aquí llega lo nuevo. Pero no a mitad de una frase
  const [vista, setVista] = useState(nota)
  if (nota !== vista && estado !== 'pendiente') {
    setVista(nota)
    setTitulo(nota.titulo)
    setTexto(nota.contenido)
  }
  return (
    <>
      <Fila reparte="space-between" alinea="baseline" g={16}>
        <input
          className="titulo-de-nota t-titulo-medio"
          aria-label="Título de la nota"
          value={titulo}
          onChange={(e) => {
            setTitulo(e.target.value)
            // Una nota sin nombre no se podría elegir en la lista
            apunta({ titulo: e.target.value.trim() || 'Sin título' })
          }}
        />
        <span className="t-dato suave" role="status">
          {DICE[estado]}
        </span>
        {estado === 'mal' && <Accion onClick={reintenta}>Reintentar</Accion>}
        <Accion onClick={() => setBorrando(true)}>Borrar</Accion>
      </Fila>
      <textarea
        className="papel t-lore"
        aria-label="Texto de la nota"
        placeholder="Escribe lo que no quieras olvidar"
        value={texto}
        onChange={(e) => {
          setTexto(e.target.value)
          apunta({ contenido: e.target.value })
        }}
      />
      {borrando && (
        <Confirmar
          titulo={`Borrar ${nota.titulo}`}
          texto="No se puede deshacer."
          boton="Borrar nota"
          confirma={async () => (await borraTexto(nota)) && alBorrar()}
          cierra={() => setBorrando(false)}
        />
      )}
    </>
  )
}
export default function Notas() {
  const hoja = useHojaActual()
  const { puedeEditar } = useQuien()
  const puede = useEdicion(hoja.dueno)
  const { creaNota } = useAcciones(hoja)
  const { data: textos, error, mutate } = useTextos(hoja.id)
  const [params, setParams] = useSearchParams()
  const lista = deClase(textos ?? [], 'nota')
  const cual = lista.find((n) => n.id === Number(params.get('nota'))) ?? lista[0]
  async function nueva() {
    const id = await creaNota({
      titulo: 'Nota nueva',
      orden: (lista.at(-1)?.orden ?? 0) + 1,
    })
    if (id) setParams({ nota: String(id) }, { preventScrollReset: true })
  }
  return (
    <div className="margen">
      <title>{`${hoja.nombre}, notas, Scavengers`}</title>
      <CabeceraCompacta hoja={hoja} fondo={336} />
      <div className="cuerpo-de-notas">
        <div className="lista-de-notas">
          <Apartado titulo="Notas" g={16}>
            {puede && (
              <Accion className="accion nueva-nota" onClick={nueva}>
                + Nueva nota
              </Accion>
            )}
            <nav aria-label="Notas">
              {lista.map((n) => (
                <EnlaceLateral
                  key={n.id}
                  a={`?nota=${n.id}`}
                  texto={n.titulo}
                  activo={n === cual}
                />
              ))}
            </nav>
          </Apartado>
        </div>
        <Columna g={24} style={{ minWidth: 0 }}>
          {error && <NoCarga que="las notas" reintenta={() => mutate()} />}
          {!textos && !error && <Cargando filas={6} />}
          {textos && cual && puede && (
            <NotaAbierta
              key={cual.id}
              hoja={hoja}
              nota={cual}
              alBorrar={() => setParams({}, { preventScrollReset: true })}
            />
          )}
          {textos && cual && !puede && (
            <>
              <h2 className="t-titulo-medio">{cual.titulo}</h2>
              <div className="papel">
                <Prosa relato>{cual.contenido || '[nota vacía]'}</Prosa>
              </div>
            </>
          )}
          {textos && !cual && (
            <div className="papel">
              <p className="t-lore suave">
                {puedeEditar(hoja.dueno)
                  ? 'Todavía no hay notas. Las que escribas las puede leer cualquiera.'
                  : 'Todavía no hay notas.'}
              </p>
            </div>
          )}
        </Columna>
      </div>
    </div>
  )
}
