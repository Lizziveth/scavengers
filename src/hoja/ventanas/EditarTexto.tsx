import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { nombreDe } from '../../lib/hoja/equipo.ts'
import {
  comoSeGuarda,
  ESTADOS,
  type Clase,
  type TextoDeHoja,
} from '../../lib/hoja/textos.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Confirmar } from '../../piezas/Confirmar.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import '../../piezas/Papel.css'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
type Campos = {
  /** Lo que se lee arriba al crear uno nuevo */
  nuevo: string
  titulo: string
  /** El segundo campo. Los lugares no lo tienen */
  contenido?: string
}
const CAMPOS: Record<Clase, Campos> = {
  capitulo: { nuevo: 'Nuevo capítulo', titulo: 'Título', contenido: 'Texto' },
  hecho: { nuevo: 'Nuevo hecho', titulo: 'Qué sucedió', contenido: 'Cuándo' },
  objetivo: { nuevo: 'Nuevo objetivo', titulo: 'Qué hay que hacer' },
  combate: { nuevo: 'Nuevo combate', titulo: 'Contra quién', contenido: 'Resultado' },
  aliado: { nuevo: 'Nuevo aliado', titulo: 'Nombre', contenido: 'Quién es' },
  pareja: { nuevo: 'Nueva pareja', titulo: 'Nombre', contenido: 'Quién es' },
  familia: { nuevo: 'Nuevo familiar', titulo: 'Nombre', contenido: 'Parentesco' },
  enemigo: { nuevo: 'Nuevo enemigo', titulo: 'Nombre', contenido: 'Quién es' },
  sello: { nuevo: 'Nuevo sello', titulo: 'Nombre', contenido: 'Qué le hace' },
  lugar: { nuevo: 'Nuevo lugar', titulo: 'Nombre' },
}
type Props = {
  hoja: Hoja
  clase: Clase
  texto?: TextoDeHoja
  /** El sitio que le toca si es nuevo */
  orden: number
  cierra: () => void
}
export function EditarTexto({ hoja, clase, texto, orden, cierra }: Props) {
  const { guardaTexto, borraTexto } = useAcciones(hoja)
  const [datos, setDatos] = useState(texto?.datos ?? {})
  const [borrando, setBorrando] = useState(false)
  const campos = CAMPOS[clase]
  const largo = clase === 'capitulo'
  const esHecho = clase === 'hecho'
  async function guarda(formulario: FormData) {
    const lee = (campo: string) => String(formulario.get(campo) ?? '').trim()
    const bien = await guardaTexto(texto?.id ?? null, {
      ...comoSeGuarda(clase, {
        ...datos,
        ...(esHecho && { descripcion: lee('descripcion') || undefined }),
      }),
      titulo: lee('titulo'),
      contenido: lee('contenido'),
      orden: texto?.orden ?? orden,
    })
    if (bien) cierra()
  }
  if (texto && borrando) {
    return (
      <Confirmar
        titulo={`Borrar ${texto.titulo}`}
        texto="No se puede deshacer."
        boton="Borrar"
        confirma={() => borraTexto(texto)}
        cierra={cierra}
      />
    )
  }
  return (
    <Ventana
      titulo={texto ? texto.titulo : campos.nuevo}
      cierra={cierra}
      ancho={largo ? 720 : esHecho ? 880 : undefined}
    >
      <form action={guarda}>
        <Columna g={16}>
          <CampoTexto
            etiqueta={campos.titulo}
            name="titulo"
            defaultValue={texto?.titulo}
            required
          />
          {campos.contenido && !largo && (
            <CampoTexto
              etiqueta={campos.contenido}
              name="contenido"
              defaultValue={texto?.contenido}
            />
          )}
          {esHecho && (
            <CampoLargo
              etiqueta="Descripción, si quieres contarlo"
              name="descripcion"
              className="papel t-lore"
              defaultValue={texto?.datos.descripcion}
            />
          )}
          {clase === 'objetivo' && (
            <Fila g={16}>
              <Columna llena>
                <Selector
                  etiqueta="Clase"
                  opciones={['Objetivo', 'Misión']}
                  value={datos.clase ?? 'Objetivo'}
                  onChange={(e) => setDatos({ ...datos, clase: e.target.value })}
                />
              </Columna>
              <Columna llena>
                <Selector
                  etiqueta="Estado"
                  opciones={Object.entries(ESTADOS).map(
                    ([valor, [nombre]]) => [valor, nombre] as const,
                  )}
                  value={datos.estado || 'curso'}
                  onChange={(e) =>
                    setDatos({
                      ...datos,
                      estado: e.target.value as keyof typeof ESTADOS,
                    })
                  }
                />
              </Columna>
            </Fila>
          )}
          {largo && (
            <>
              <CampoLargo
                etiqueta="Texto. Deja una línea vacía entre párrafos"
                name="contenido"
                rows={14}
                defaultValue={texto?.contenido}
              />
              <Objetos hoja={hoja} datos={datos} cambia={setDatos} />
            </>
          )}
          <PieDeVentana>
            {texto && <Boton onClick={() => setBorrando(true)}>Borrar</Boton>}
            <Boton type="submit" tipo="primario">
              Guardar
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
type PropsObjetos = {
  hoja: Hoja
  datos: TextoDeHoja['datos']
  cambia: (datos: TextoDeHoja['datos']) => void
}
/** Qué objetos de la mochila salen en el capítulo */
function Objetos({ hoja, datos, cambia }: PropsObjetos) {
  const puestos = datos.objetos ?? []
  const suyos = [...new Set([...puestos, ...hoja.objetos.map(nombreDe)])]
  if (!suyos.length) return null
  return (
    <Columna g={8}>
      <span>Objetos de este capítulo</span>
      <Fila g={8} style={{ flexWrap: 'wrap', maxHeight: 112, overflow: 'auto' }}>
        {suyos.map((nombre) => {
          const esta = puestos.includes(nombre)
          return (
            <Filtro
              key={nombre}
              activo={esta}
              alPulsar={() =>
                cambia({
                  ...datos,
                  objetos: esta
                    ? puestos.filter((p) => p !== nombre)
                    : [...puestos, nombre],
                })
              }
            >
              {nombre}
            </Filtro>
          )
        })}
      </Fila>
    </Columna>
  )
}
