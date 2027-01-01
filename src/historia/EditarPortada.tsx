import type { Pagina } from '../lib/mecanicas/tipos.ts'
import { useWiki } from '../lib/wiki.ts'
import { CampoLargo, CampoTexto } from '../piezas/Campo.tsx'
import { VentanaDeWiki } from '../piezas/VentanaDeWiki.tsx'
/** El título y el texto de la portada. Los sucesos se editan en su página */
export function EditarPortada({
  portada,
  cierra,
}: {
  portada: Pagina
  cierra: () => void
}) {
  const { guarda } = useWiki('paginas')
  async function alGuardar(campos: FormData) {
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
    </VentanaDeWiki>
  )
}
