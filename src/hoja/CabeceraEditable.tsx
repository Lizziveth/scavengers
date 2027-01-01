import type { Hoja } from '../lib/hoja/tipos.ts'
import { useSubida } from '../lib/subida.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { Archivo, SubeImagen } from '../piezas/SubeImagen.tsx'
import { Barras, Insignias, Nivel } from './CabeceraGrande.tsx'
import { Elementos } from './Elementos.tsx'
import { Retrato } from './Retrato.tsx'
type Cambios = Partial<Pick<Hoja, 'nombre' | 'apodo' | 'imagen'>>
type Props = {
  hoja: Hoja
  cambia: (cambios: Cambios) => void
  sube: () => void
  elementos: () => void
  guarda: () => void
  guardando: boolean
}
const RETRATO = { width: 408, height: 544 }
export function CabeceraEditable(p: Props) {
  const { hoja, cambia, sube, elementos, guarda, guardando } = p
  const alSubir = (imagen: string) => cambia({ imagen })
  const { estado, elige } = useSubida(alSubir)
  return (
    <section className="cabecera-grande corta margen">
      <div className="fondo-escenario f-escenario" />
      <h1 className="solo-lector">Editar la hoja de {hoja.nombre || '[nombre]'}</h1>
      <div className="textos">
        <Fila g={24} alinea="flex-start" className="nombre-y-apodo">
          <CampoTexto
            etiqueta="Nombre"
            value={hoja.nombre}
            error={hoja.nombre.trim() ? undefined : 'Falta el nombre'}
            onChange={(e) => cambia({ nombre: e.target.value })}
          />
          <CampoTexto
            etiqueta="Apodo"
            value={hoja.apodo ?? ''}
            placeholder="[apodo]"
            onChange={(e) => cambia({ apodo: e.target.value || null })}
          />
        </Fila>
        <Fila g={8} style={{ minHeight: 48 }}>
          <Fila g={8} llena style={{ flexWrap: 'wrap' }}>
            <Insignias hoja={hoja} />
            <Nivel hoja={hoja} sube={sube} />
          </Fila>
          <EnlaceBoton to=".">Cancelar</EnlaceBoton>
          <Boton tipo="primario" onClick={guarda} cargando={guardando && 'Guardando…'}>
            Guardar hoja
          </Boton>
        </Fila>
        <Elementos hoja={hoja} abre={elementos} />
        <Barras hoja={hoja} />
      </div>
      <div className="en-arco">
        {hoja.imagen ? (
          <>
            <Retrato imagen={hoja.imagen} nombre={hoja.nombre} ancho={408} alto={544} />
            <label className="cambiar-imagen boton secundario">
              {estado === 'subiendo' && 'Subiendo…'}
              {estado === 'grande' && 'Pesa demasiado, prueba otra'}
              {estado === 'fallo' && 'No se ha podido subir'}
              {!estado && 'Cambiar imagen'}
              <Archivo nombre="Cambiar imagen" elige={elige} />
            </label>
          </>
        ) : (
          <SubeImagen alSubir={alSubir} estilo={RETRATO} />
        )}
      </div>
    </section>
  )
}
