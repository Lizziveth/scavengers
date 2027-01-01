import { useActionState, useState } from 'react'
import { useNavigate } from 'react-router'
import { useSWRConfig } from 'swr'
import { NATURALES } from '../../lib/elementos.ts'
import { comoAjustes } from '../../lib/hoja/elementos.ts'
import { primeraClase } from '../../lib/hoja/evolucion.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { inicialesCon, useUsos } from '../../lib/mecanicas/usos.ts'
import { useQuien } from '../../lib/quien.ts'
import { conSlugLibre } from '../../lib/slug.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { EligeElementos } from '../../piezas/Elemento.tsx'
import { ElementoInicial } from '../../piezas/ElementoInicial.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
export function NuevoPersonaje({ cierra }: { cierra: () => void }) {
  const { perfil } = useQuien()
  const { data: origenes = [] } = useOrigenes()
  const { mutate } = useSWRConfig()
  const navega = useNavigate()
  const [nombre, setNombre] = useState('')
  const [clase, setClase] = useState('')
  const [raza, setRaza] = useState('')
  const [contra, setContra] = useState('')
  const [elementos, setElementos] = useState<string[]>([])
  const [imagen, setImagen] = useState<string | null>(null)
  const deTipo = (tipo: string) =>
    origenes
      // Sin las evoluciones: esas vienen de otra
      .filter((o) => o.tipo === tipo && !o.padre_id)
      .map((o) => [String(o.id), o.nombre] as const)
  const suClase = origenes.find((o) => String(o.id) === clase)
  const esAnti = suClase?.slug === 'anti-class'
  // El elementalista empieza con uno; los demás, con los que tengan
  const conUno = suClase?.slug === 'elementalista'
  const { naturales, otros } = inicialesCon(useUsos().usos)
  const deInicio = [...naturales, ...otros]
  const suyos = conUno
    ? elementos.filter((e) => deInicio.includes(e)).slice(0, 1)
    : elementos.filter((e) => NATURALES.includes(e))
  const [error, crea, creando] = useActionState(async () => {
    const limpio = nombre.trim()
    if (!limpio) return 'Falta el nombre'
    const vacia = { stats: {}, recursos: {}, ajustes: {} }
    const numeros = suClase ? primeraClase(vacia, [suClase], 1) : vacia
    const ajustes = {
      ...numeros.ajustes,
      ...(suyos.length && comoAjustes(suyos)),
    }
    const r = await conSlugLibre(limpio, (slug) =>
      supabase
        .from('personajes')
        .insert({
          slug,
          nombre: limpio,
          imagen,
          dueno: perfil?.id,
          ...numeros,
          ajustes,
        })
        .select('id, slug')
        .single(),
    )
    if (r.error || !r.data) return 'No se ha podido crear. Vuelve a intentarlo'
    for (const nuevo of [clase, raza].filter(Boolean)) {
      await supabase.rpc('anadir_origen', { hoja: r.data.id, nuevo: Number(nuevo) })
    }
    if (esAnti) {
      await supabase.rpc('contrarresta', { hoja: r.data.id, clase: Number(contra) })
    }
    mutate('personajes')
    navega(`/personajes/${r.data.slug}`)
    return ''
  }, '')
  return (
    <Ventana titulo="Nuevo personaje" cierra={cierra}>
      <form action={crea}>
        <Columna g={16}>
          <Fila g={24} alinea="flex-end">
            <SubeImagen
              imagen={imagen}
              alSubir={setImagen}
              estilo={{ width: 112, height: 144 }}
            />
            <Columna g={16} llena>
              <CampoTexto
                etiqueta="Nombre"
                value={nombre}
                placeholder="Nombre del personaje"
                error={error}
                required
                onChange={(e) => setNombre(e.target.value)}
              />
              <Selector
                etiqueta="Clase"
                vacio="Elige una clase"
                opciones={deTipo('clase')}
                value={clase}
                onChange={(e) => setClase(e.target.value)}
              />
            </Columna>
          </Fila>
          {esAnti && (
            <Selector
              etiqueta="Clase que contrarresta"
              required
              vacio="Elige una clase"
              opciones={deTipo('clase').filter(([id]) => id !== clase)}
              value={contra}
              onChange={(e) => setContra(e.target.value)}
            />
          )}
          <Selector
            etiqueta="Raza"
            vacio="Elige una raza"
            opciones={deTipo('raza')}
            value={raza}
            onChange={(e) => setRaza(e.target.value)}
          />
          {conUno ? (
            <ElementoInicial elegido={suyos} elige={setElementos} />
          ) : (
            <EligeElementos
              titulo="Elementos, si maneja alguno"
              lista={NATURALES}
              elegidos={suyos}
              cambia={setElementos}
            />
          )}
          <p className="suave">El resto de la hoja se completa después.</p>
          <PieDeVentana>
            <Boton onClick={cierra}>Cancelar</Boton>
            <Boton type="submit" tipo="primario" cargando={creando && 'Creando…'}>
              Crear personaje
            </Boton>
          </PieDeVentana>
        </Columna>
      </form>
    </Ventana>
  )
}
