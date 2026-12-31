import { useState } from 'react'
import { useNavigate } from 'react-router'
import { useSesiones } from '../lib/historia/pedir.ts'
import type { Sesion } from '../lib/historia/tipos.ts'
import { usePersonajes } from '../lib/hoja/lista.ts'
import { aParejas, deParejas } from '../lib/pares.ts'
import { useWiki } from '../lib/wiki.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../piezas/Campo.tsx'
import { Filtro } from '../piezas/Filtro.tsx'
import { VentanaDeWiki } from '../piezas/VentanaDeWiki.tsx'
type Props = { sesion?: Sesion; cierra: () => void }
export function EditarSesion({ sesion, cierra }: Props) {
  const { guarda, borra } = useWiki('sesiones')
  const { data: sesiones = [] } = useSesiones()
  const { data: personajes = [] } = usePersonajes()
  const [participan, setParticipan] = useState(sesion?.participan ?? [])
  const [oculta, setOculta] = useState(sesion?.oculta ?? false)
  const ir = useNavigate()
  async function alGuardar(campos: FormData) {
    const lee = (campo: string) => String(campos.get(campo) ?? '').trim()
    const numero = Number(lee('numero'))
    const datos = {
      numero,
      titulo: lee('titulo'),
      fecha: lee('fecha') || null,
      lugar: lee('lugar') || null,
      resumen: lee('resumen') || null,
      contenido: lee('contenido'),
      cambios: aParejas(lee('cambios')),
      participan,
      oculta,
    }
    if (!(await guarda(sesion?.id ?? null, datos, `Sesión ${numero}`))) return
    cierra()
    if (sesion?.numero !== numero) ir(`/historia/sesiones/${numero}`)
  }
  return (
    <VentanaDeWiki
      titulo={sesion ? `Sesión ${sesion.numero}` : 'Nueva sesión'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        sesion && {
          que: `la sesión ${sesion.numero}`,
          texto: 'Se pierde todo lo que se escribió en ella. No se puede deshacer.',
          hazlo: async () => {
            if (await borra(sesion.id, `Sesión ${sesion.numero}`)) {
              ir('/historia/sesiones')
            }
          },
        }
      }
    >
      <Fila g={16} alinea="flex-start">
        <div style={{ width: 96 }}>
          <CampoTexto
            etiqueta="Número"
            name="numero"
            inputMode="numeric"
            pattern="[0-9]+"
            defaultValue={sesion?.numero ?? (sesiones[0]?.numero ?? 0) + 1}
            required
          />
        </div>
        <Columna llena>
          <CampoTexto
            etiqueta="Título"
            name="titulo"
            defaultValue={sesion?.titulo}
            required
          />
        </Columna>
      </Fila>
      <Fila g={16} alinea="flex-start">
        <Columna llena>
          <CampoTexto
            etiqueta="Fecha"
            type="date"
            name="fecha"
            defaultValue={sesion?.fecha ?? ''}
          />
        </Columna>
        <Columna llena>
          <CampoTexto
            etiqueta="Lugar"
            name="lugar"
            placeholder="Bonta"
            defaultValue={sesion?.lugar ?? ''}
          />
        </Columna>
      </Fila>
      <CampoLargo
        etiqueta="Resumen, dos frases"
        name="resumen"
        rows={2}
        defaultValue={sesion?.resumen ?? ''}
      />
      <CampoLargo
        etiqueta="Lo que pasó. Escribe [[Bonta]] para enlazar algo de la wiki"
        name="contenido"
        rows={12}
        defaultValue={sesion?.contenido}
      />
      <CampoLargo
        etiqueta="Cambios, uno por línea. Mara: perdió su arco"
        name="cambios"
        rows={3}
        defaultValue={deParejas(sesion?.cambios)}
      />
      <Columna g={8}>
        <span>Participaron</span>
        <Fila g={8} style={{ flexWrap: 'wrap' }}>
          {personajes.map((p) => {
            const esta = participan.includes(p.id)
            return (
              <Filtro
                key={p.id}
                activo={esta}
                alPulsar={() =>
                  setParticipan(
                    esta
                      ? participan.filter((id) => id !== p.id)
                      : [...participan, p.id],
                  )
                }
              >
                {p.nombre}
              </Filtro>
            )
          })}
        </Fila>
      </Columna>
    </VentanaDeWiki>
  )
}
