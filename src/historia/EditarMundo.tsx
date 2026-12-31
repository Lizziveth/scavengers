import { useState } from 'react'
import { useNavigate } from 'react-router'
import {
  TIPOS_DE_MUNDO,
  type DelMundo,
  type TipoDeMundo,
} from '../lib/historia/tipos.ts'
import { aParejas, deParejas } from '../lib/pares.ts'
import { direccion } from '../lib/retrato.ts'
import { aSlug } from '../lib/slug.ts'
import { useWiki } from '../lib/wiki.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../piezas/Campo.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { SubeImagen } from '../piezas/SubeImagen.tsx'
import { VentanaDeWiki } from '../piezas/VentanaDeWiki.tsx'
const TIPOS = Object.entries(TIPOS_DE_MUNDO).map(
  ([valor, [uno]]) => [valor, uno] as const,
)
/** Lo que se suele contar de cada uno. Se puede cambiar */
const FICHAS: Record<TipoDeMundo, string> = {
  personaje: 'Relación: \nRaza: \nClase: \nLugar: \nGrupo: ',
  lugar: 'Gobierna: \nSe llega por: \nGente: ',
  faccion: 'Líder: \nSede: \nQuiere: ',
  criatura: 'Peligro: \nVive en: \nDébil contra: ',
}
type Props = { cosa?: DelMundo; orden: number; cierra: () => void }
export function EditarMundo({ cosa, orden, cierra }: Props) {
  const { guarda, borra } = useWiki('mundo')
  const [tipo, setTipo] = useState<TipoDeMundo>(
    (cosa?.tipo as TipoDeMundo) ?? 'personaje',
  )
  const [ficha, setFicha] = useState(deParejas(cosa?.ficha) || FICHAS[tipo])
  const [imagen, setImagen] = useState(cosa?.imagen ?? null)
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const ir = useNavigate()
  async function alGuardar(campos: FormData) {
    const lee = (campo: string) => String(campos.get(campo) ?? '').trim()
    const nombre = lee('nombre')
    const nueva = imagen !== (cosa?.imagen ?? null)
    const slug = cosa?.slug ?? aSlug(nombre)
    const datos = {
      slug,
      tipo,
      nombre,
      subtitulo: lee('subtitulo') || null,
      resumen: lee('resumen') || null,
      contenido: lee('contenido'),
      ficha: aParejas(ficha),
      imagen,
      // Una imagen nueva vale para las dos páginas
      ...(nueva && { escena: null, encuadre: null }),
      orden: cosa?.orden ?? orden,
      oculta,
    }
    if (!(await guarda(cosa?.id ?? null, datos, nombre))) return
    cierra()
    if (!cosa) ir(`/historia/mundo/${slug}`)
  }
  return (
    <VentanaDeWiki
      titulo={cosa ? cosa.nombre : 'Nueva entrada'}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto: 'Los textos que la enlazan se quedan con la palabra, sin página.',
          hazlo: async () => {
            if (await borra(cosa.id, cosa.nombre)) ir('/historia/mundo')
          },
        }
      }
    >
      <Fila g={24} alinea="flex-end">
        <SubeImagen
          imagen={imagen && direccion(imagen, '296x376')}
          alSubir={setImagen}
          arco={tipo === 'personaje'}
          estilo={{ width: 112, height: 144 }}
        />
        <Columna g={16} llena>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={cosa?.nombre}
            required
          />
          <Selector
            etiqueta="Qué es"
            opciones={TIPOS}
            value={tipo}
            onChange={(e) => {
              const otro = e.target.value as TipoDeMundo
              // Cambia la ficha solo si todavía es la de ejemplo
              if (ficha === FICHAS[tipo]) setFicha(FICHAS[otro])
              setTipo(otro)
            }}
          />
        </Columna>
      </Fila>
      <CampoTexto
        etiqueta="Debajo del nombre"
        name="subtitulo"
        placeholder="Aliada del grupo Calamity"
        defaultValue={cosa?.subtitulo ?? ''}
      />
      <CampoTexto
        etiqueta="Una frase para la lista"
        name="resumen"
        defaultValue={cosa?.resumen ?? ''}
      />
      <CampoLargo
        etiqueta="Su historia. Escribe [[Bonta]] para enlazar algo de la wiki"
        name="contenido"
        rows={10}
        defaultValue={cosa?.contenido}
      />
      <CampoLargo
        etiqueta="Ficha, un dato por línea"
        rows={5}
        value={ficha}
        onChange={(e) => setFicha(e.target.value)}
      />
    </VentanaDeWiki>
  )
}
