import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import type { Companero, Hoja } from '../../lib/hoja/tipos.ts'
import { direccion } from '../../lib/retrato.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const FORMAS = [
  ['grande', 'Con retrato grande y nivel'],
  ['pequena', 'Tarjeta con etiqueta'],
] as const
type Props = { hoja: Hoja; companero?: Companero; cierra: () => void }
export function EditarCompanero({ hoja, companero, cierra }: Props) {
  const { guardaTexto, borraTexto } = useAcciones(hoja)
  const [datos, setDatos] = useState<Companero['datos']>(
    companero?.datos ?? { etiqueta: '' },
  )
  const grande = datos.nivel !== undefined
  const imagen = datos.imagen && direccion(datos.imagen, '296x376')
  async function guarda(campos: FormData) {
    const bien = await guardaTexto(companero?.id ?? null, {
      tipo: 'companero',
      titulo: String(campos.get('nombre')).trim(),
      contenido: String(campos.get('quien')).trim(),
      orden: companero?.orden ?? hoja.companeros.length + 1,
      datos,
    })
    if (bien) cierra()
  }
  return (
    <Ventana titulo={companero ? companero.titulo : 'Añadir compañero'} cierra={cierra}>
      <form action={guarda}>
        <Columna g={16}>
          <Fila g={24} alinea="flex-end">
            <SubeImagen
              imagen={imagen}
              alSubir={(nueva) => setDatos({ ...datos, imagen: nueva })}
              estilo={{ width: 112, height: 144 }}
            />
            <Columna g={16} llena>
              <CampoTexto
                etiqueta="Nombre"
                name="nombre"
                defaultValue={companero?.titulo}
                required
              />
              <Selector
                etiqueta="Cómo se ve"
                opciones={FORMAS}
                value={grande ? 'grande' : 'pequena'}
                onChange={(e) =>
                  setDatos(
                    e.target.value === 'grande'
                      ? { imagen: datos.imagen, nivel: hoja.nivel }
                      : { imagen: datos.imagen, etiqueta: '' },
                  )
                }
              />
            </Columna>
          </Fila>
          {grande ? (
            <CampoNumero
              etiqueta="Nivel"
              valor={datos.nivel ?? 1}
              cambia={(nivel) => setDatos({ ...datos, nivel })}
            />
          ) : (
            <CampoTexto
              etiqueta="Etiqueta"
              value={datos.etiqueta ?? ''}
              placeholder="Montura, mascota…"
              onChange={(e) => setDatos({ ...datos, etiqueta: e.target.value })}
            />
          )}
          <CampoLargo
            etiqueta="Quién es y qué hace"
            name="quien"
            defaultValue={companero?.contenido}
          />
          <PieDeVentana>
            {companero && (
              <Boton onClick={async () => (await borraTexto(companero)) && cierra()}>
                Borrar
              </Boton>
            )}
            <Boton type="submit" tipo="primario">
              Guardar compañero
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
