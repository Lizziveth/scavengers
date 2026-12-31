import { useState } from 'react'
import type { DelMundo } from '../lib/historia/tipos.ts'
import { deParejas, aParejas } from '../lib/pares.ts'
import { supabase } from '../lib/supabase.ts'
import { useAvisar } from '../lib/avisos.ts'
import { useWiki } from '../lib/wiki.ts'
import type { Pagina } from '../lib/mecanicas/tipos.ts'
import { CampoLargo, CampoTexto } from '../piezas/Campo.tsx'
import { VentanaDeWiki } from '../piezas/VentanaDeWiki.tsx'
type Props = { portada: Pagina; hitos: DelMundo[]; cierra: () => void }
/** El texto de la portada y la línea de tiempo, los dos a la vez */
export function EditarHitos({ portada, hitos, cierra }: Props) {
  const { guarda } = useWiki('paginas')
  const avisar = useAvisar()
  const [lineas, setLineas] = useState(
    deParejas(hitos.map((h) => [h.cuando ?? '', h.nombre])),
  )
  async function alGuardar(campos: FormData) {
    // «Año 300: Asalto a la aldea». Sin dos puntos, todo es el hecho
    const nuevos = aParejas(lineas).map(([cuando, nombre], i) => ({
      slug: `hito-${i + 1}`,
      tipo: 'hito',
      orden: i + 1,
      cuando: nombre ? cuando || null : null,
      nombre: nombre || cuando,
    }))
    const puestos = await supabase.from('mundo').upsert(nuevos, { onConflict: 'slug' })
    const sobran = hitos.slice(nuevos.length).map((h) => h.id)
    const quitados = await supabase.from('mundo').delete().in('id', sobran)
    if (puestos.error || quitados.error) {
      avisar({ tipo: 'mal', texto: 'No se ha guardado la línea de tiempo.' })
      return
    }
    const datos = {
      nombre: String(campos.get('titulo')).trim(),
      contenido: String(campos.get('texto')).trim(),
    }
    if (await guarda(portada.id, datos, datos.nombre)) cierra()
  }
  return (
    <VentanaDeWiki titulo="Portada de Historia" cierra={cierra} guarda={alGuardar}>
      <CampoTexto
        etiqueta="Título"
        name="titulo"
        defaultValue={portada.nombre}
        required
      />
      <CampoLargo
        etiqueta="Cómo es el mundo y en qué momento está la historia"
        name="texto"
        rows={4}
        defaultValue={portada.contenido}
      />
      <CampoLargo
        etiqueta="Línea de tiempo, un hecho por línea. Año 300: qué pasó"
        rows={8}
        value={lineas}
        onChange={(e) => setLineas(e.target.value)}
      />
    </VentanaDeWiki>
  )
}
