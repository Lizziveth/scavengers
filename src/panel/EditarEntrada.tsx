import { useRef, useState } from 'react'
import { useNavigate } from 'react-router'
import { EntradaGrande } from '../cronica/EntradaGrande.tsx'
import { aCambios, aSecciones, type Seccion } from '../lib/cronica/secciones.ts'
import type { Entrada } from '../lib/cronica/tipos.ts'
import { haceCuanto, hoy } from '../lib/fecha.ts'
import { useWiki } from '../lib/wiki.ts'
import { TituloDePagina } from '../marco/TituloDePagina.tsx'
import { Cabecera } from '../mecanicas/Cabecera.tsx'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { SinGuardar } from '../piezas/SinGuardar.tsx'
import { BloqueEditable } from './BloqueEditable.tsx'
import './EditarEntrada.css'
const CATEGORIAS = ['Mecánicas', 'Objetos', 'Personajes', 'Historia', 'Web']
const LINEA = { tipo: '+', texto: '' } as const
const SECCION: Seccion = { nombre: '', cambios: [LINEA] }
function empieza(e: Entrada | undefined, version: string) {
  const secciones = aSecciones(e?.cambios ?? [])
  return {
    version: e?.version ?? version,
    titulo: e?.titulo ?? '',
    categoria: e?.categoria ?? '',
    fecha: e ? (e.fecha ?? '') : hoy(),
    secciones: secciones.length ? secciones : [SECCION],
  }
}
type Props = { entrada?: Entrada; siguiente: string }
export function EditarEntrada({ entrada: e, siguiente }: Props) {
  const { guarda } = useWiki('cronica')
  const [d, setD] = useState(() => empieza(e, siguiente))
  const guardado = useRef(JSON.stringify(d))
  const [falta, setFalta] = useState(false)
  const [guardando, setGuardando] = useState(false)
  const ir = useNavigate()
  const cambia = (cambios: Partial<typeof d>) => setD({ ...d, ...cambios })
  const cambiaSeccion = (cual: number, cambios: Partial<Seccion>) =>
    cambia({
      secciones: d.secciones.map((s, i) => (i === cual ? { ...s, ...cambios } : s)),
    })
  const datos = {
    version: d.version.trim(),
    titulo: d.titulo.trim(),
    categoria: d.categoria || null,
    fecha: d.fecha || null,
    cambios: aCambios(d.secciones),
  }
  async function alGuardar(publicada: string | null, aviso: string) {
    if (!datos.version || !datos.titulo) return setFalta(true)
    setGuardando(true)
    const suya = { ...datos, publicada }
    const fila = await guarda<Entrada>(e?.id ?? null, suya, datos.version, aviso)
    setGuardando(false)
    if (!fila) return
    guardado.current = JSON.stringify(d)
    ir(`/panel?entrada=${fila.id}`, { replace: true, preventScrollReset: true })
  }
  const borrador = () => alGuardar(null, `Borrador guardado: ${datos.version}`)
  const publica = () =>
    alGuardar(
      e?.publicada ?? new Date().toISOString(),
      `${e?.publicada ? 'Guardado' : 'Publicado'}: ${datos.version}`,
    )
  return (
    <>
      <SinGuardar hay={() => JSON.stringify(d) !== guardado.current} />
      <Cabecera alto={280}>
        <TituloDePagina titulo={e ? `Editar ${e.version}` : 'Nueva entrada'}>
          <Fila g={16} className="guardar-entrada">
            {e && (
              <span className="t-dato suave">
                {e.publicada ? 'Publicada, cambiada' : 'Borrador guardado'}{' '}
                {haceCuanto(e.cambiada)}
              </span>
            )}
            <Boton onClick={borrador} disabled={guardando}>
              {e?.publicada ? 'Volver a borrador' : 'Guardar borrador'}
            </Boton>
            <Boton tipo="primario" onClick={publica} disabled={guardando}>
              {e?.publicada ? 'Guardar entrada' : 'Publicar entrada'}
            </Boton>
          </Fila>
        </TituloDePagina>
      </Cabecera>
      <div className="margen escribir-entrada">
        <Columna g={24} className="formulario">
          <Fila g={16} alinea="flex-start" className="version-fecha-y-categoria">
            <CampoTexto
              etiqueta="Versión"
              value={d.version}
              error={falta && !datos.version ? 'Falta' : undefined}
              onChange={(ev) => cambia({ version: ev.target.value })}
            />
            <CampoTexto
              etiqueta="Fecha"
              type="date"
              value={d.fecha}
              onChange={(ev) => cambia({ fecha: ev.target.value })}
            />
            <Selector
              etiqueta="Categoría"
              vacio="[categoría]"
              opciones={CATEGORIAS}
              value={d.categoria}
              onChange={(ev) => cambia({ categoria: ev.target.value })}
            />
          </Fila>
          <CampoTexto
            etiqueta="Título"
            value={d.titulo}
            error={falta && !datos.titulo ? 'Falta el título' : undefined}
            onChange={(ev) => cambia({ titulo: ev.target.value })}
          />
          {d.secciones.map((s, i) => (
            <Columna key={i} g={8} className="seccion-editable">
              <CampoTexto
                etiqueta="Sección"
                value={s.nombre}
                placeholder="White Knight, habilidades"
                onChange={(ev) => cambiaSeccion(i, { nombre: ev.target.value })}
              />
              {s.cambios.map((c, n) => (
                <BloqueEditable
                  key={n}
                  {...c}
                  cambia={(nuevo) =>
                    cambiaSeccion(i, {
                      cambios: s.cambios.map((x, m) => (m === n ? nuevo : x)),
                    })
                  }
                  quita={() =>
                    cambiaSeccion(i, { cambios: s.cambios.filter((_, m) => m !== n) })
                  }
                />
              ))}
              <Fila g={24}>
                <Accion
                  onClick={() => cambiaSeccion(i, { cambios: [...s.cambios, LINEA] })}
                >
                  + Añadir cambio
                </Accion>
                {!s.cambios.length && (
                  <Accion
                    onClick={() =>
                      cambia({ secciones: d.secciones.filter((_, m) => m !== i) })
                    }
                  >
                    Quitar sección
                  </Accion>
                )}
              </Fila>
            </Columna>
          ))}
          <Accion
            style={{ alignSelf: 'flex-start' }}
            onClick={() => cambia({ secciones: [...d.secciones, SECCION] })}
          >
            + Añadir sección
          </Accion>
        </Columna>
        <Columna g={12} llena>
          <h2 className="t-dato suave">Así se verá en Inicio</h2>
          <div className="asi-se-vera f-superficie" inert>
            <EntradaGrande entrada={datos} pequena>
              <span className="accion" style={{ alignSelf: 'flex-start' }}>
                Leer cambios completos
              </span>
            </EntradaGrande>
          </div>
        </Columna>
      </div>
    </>
  )
}
