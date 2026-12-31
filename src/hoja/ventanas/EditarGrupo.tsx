import { useState } from 'react'
import { useGuardarHoja } from '../../lib/hoja/guardar.ts'
import { usePersonajes } from '../../lib/hoja/lista.ts'
import type { Grupo, Hoja, Integrante } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
import { Panel } from '../../piezas/Panel.tsx'
import { Selector } from '../../piezas/Selector.tsx'
const VACIO: Grupo = { nombre: '', objetivo: '', detalle: '', quienes: [] }
type Props = { hoja: Hoja; cierra: () => void }
export function EditarGrupo({ hoja, cierra }: Props) {
  const guardar = useGuardarHoja(hoja)
  const { data: personajes = [] } = usePersonajes()
  const [grupo, setGrupo] = useState(hoja.ajustes.grupo ?? VACIO)
  const pon = (cambios: Partial<Grupo>) => setGrupo({ ...grupo, ...cambios })
  const cambia = (cual: number, cambios: Partial<Integrante>) =>
    pon({
      quienes: grupo.quienes.map((q, i) => (i === cual ? { ...q, ...cambios } : q)),
    })
  async function guarda() {
    const quienes = grupo.quienes.filter((q) => q.nombre.trim())
    const nuevo = grupo.nombre.trim() ? { ...grupo, quienes } : undefined
    if (await guardar({ ajustes: { ...hoja.ajustes, grupo: nuevo } })) cierra()
  }
  const otros = personajes.filter((p) => p.id !== hoja.id)
  return (
    <Panel
      titulo="Su grupo"
      cierra={cierra}
      pie={
        <>
          <Boton tipo="primario" onClick={guarda}>
            Guardar grupo
          </Boton>
          <Boton onClick={cierra}>Cancelar</Boton>
        </>
      }
    >
      <CampoTexto
        etiqueta="Nombre del grupo"
        value={grupo.nombre}
        onChange={(e) => pon({ nombre: e.target.value })}
      />
      <CampoLargo
        etiqueta="Objetivo"
        rows={2}
        value={grupo.objetivo}
        onChange={(e) => pon({ objetivo: e.target.value })}
      />
      <CampoLargo
        etiqueta="Qué están haciendo ahora"
        rows={2}
        value={grupo.detalle}
        onChange={(e) => pon({ detalle: e.target.value })}
      />
      {grupo.quienes.map((q, i) => (
        <Columna key={i} g={8} className="integrante-editable">
          <Fila reparte="space-between">
            <b className="t-boton">{q.nombre || 'Alguien'}</b>
            <Accion
              aria-label={`Quitar a ${q.nombre || 'este integrante'}`}
              onClick={() => pon({ quienes: grupo.quienes.filter((_, n) => n !== i) })}
            >
              Quitar
            </Accion>
          </Fila>
          <Selector
            etiqueta="Su hoja"
            vacio="No tiene hoja"
            opciones={otros.map((p) => [p.slug, p.nombre] as const)}
            value={q.slug ?? ''}
            onChange={(e) => {
              const suyo = otros.find((p) => p.slug === e.target.value)
              cambia(i, { slug: suyo?.slug, nombre: suyo?.nombre ?? q.nombre })
            }}
          />
          <CampoTexto
            etiqueta="Nombre"
            value={q.nombre}
            onChange={(e) => cambia(i, { nombre: e.target.value })}
          />
          <CampoTexto
            etiqueta="Clase, raza y nivel"
            value={q.texto}
            onChange={(e) => cambia(i, { texto: e.target.value })}
          />
        </Columna>
      ))}
      <Accion
        style={{ alignSelf: 'flex-start' }}
        onClick={() => pon({ quienes: [...grupo.quienes, { nombre: '', texto: '' }] })}
      >
        + Añadir integrante
      </Accion>
    </Panel>
  )
}
