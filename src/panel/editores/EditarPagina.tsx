import { useState } from 'react'
import { leeDe } from '../../lib/campos.ts'
import { CATEGORIAS, type Nivel, type Pagina } from '../../lib/mecanicas/tipos.ts'
import { aLineas } from '../../lib/pares.ts'
import { aSlug } from '../../lib/slug.ts'
import { useWiki } from '../../lib/wiki.ts'
import { Columna } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
import { Niveles } from './Niveles.tsx'
const TITULOS = {
  regla: 'Nueva regla',
  estado: 'Nuevo estado alterado',
  termino: 'Nuevo término',
  portada: 'Portada',
  elemento: 'Elemento',
  fusion: 'Fusión',
}
const CLASES = Object.entries(CATEGORIAS).map(
  ([valor, [texto]]) => [valor, texto] as const,
)
type Props = { cosa?: Pagina; tipo?: Pagina['tipo']; cierra: () => void }
export function EditarPagina({ cosa, tipo = cosa?.tipo ?? 'regla', cierra }: Props) {
  const { guarda, borra } = useWiki('paginas')
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const esPortada = tipo === 'portada'
  // De un elemento solo cambia su descripción: el nombre y el dibujo son fijos
  const fijo = tipo === 'elemento' || tipo === 'fusion'
  // Una portada guarda nombres o una imagen. Lo demás, niveles
  const [niveles, setNiveles] = useState<Nivel[]>(
    esPortada ? [] : (cosa?.niveles ?? []),
  )
  const [destaca, setDestaca] = useState(
    esPortada ? ((cosa?.niveles ?? []) as unknown as string[]).join('\n') : '',
  )
  const imagen = /^(\/|https?:)/.test(destaca) ? destaca.split('\n')[0] : null
  async function alGuardar(campos: FormData) {
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = fijo && cosa ? cosa.nombre : texto('nombre')
    const datos = {
      slug: cosa?.slug ?? aSlug(nombre),
      tipo,
      nombre,
      nombre_en: oNada('nombre_en'),
      categoria: oNada('categoria'),
      resumen: oNada('resumen'),
      contenido: texto('contenido'),
      niveles: esPortada ? aLineas(destaca) : niveles,
      orden: campos.has('orden') ? numero('orden') : (cosa?.orden ?? 0),
      oculta,
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa ? `${esPortada ? 'Portada de ' : ''}${cosa.nombre}` : TITULOS[tipo]}
      cierra={cierra}
      guarda={alGuardar}
      oculta={esPortada || fijo ? undefined : { valor: oculta, cambia: setOculta }}
      borra={
        cosa && !esPortada && !fijo
          ? {
              que: cosa.nombre,
              texto: 'Los textos que la enlazan se quedan con la palabra, sin página.',
              hazlo: async () => {
                if (await borra(cosa.id, cosa.nombre)) cierra()
              },
            }
          : undefined
      }
    >
      {!fijo && (
        <CampoTexto
          etiqueta="Nombre"
          name="nombre"
          defaultValue={cosa?.nombre}
          required
        />
      )}
      {!esPortada && !fijo && (
        <div className="mitades">
          <CampoTexto
            etiqueta="En inglés, si cambia"
            name="nombre_en"
            defaultValue={cosa?.nombre_en ?? ''}
          />
          {tipo === 'estado' ? (
            <Selector
              etiqueta="Clase de estado"
              name="categoria"
              vacio="Sin decir"
              opciones={CLASES}
              defaultValue={cosa?.categoria ?? ''}
            />
          ) : (
            <CampoTexto
              etiqueta="Orden en la lista"
              name="orden"
              inputMode="numeric"
              defaultValue={cosa?.orden ?? 0}
            />
          )}
        </div>
      )}
      {!fijo && (
        <CampoLargo
          etiqueta={esPortada ? 'Texto corto' : 'Una frase, la de las vistas previas'}
          name="resumen"
          rows={2}
          defaultValue={cosa?.resumen ?? ''}
        />
      )}
      <CampoLargo
        etiqueta="Texto. Escribe [[Enfermo]] para enlazar algo de la wiki"
        name="contenido"
        rows={8}
        defaultValue={cosa?.contenido}
      />
      {(tipo === 'estado' || tipo === 'regla') && (
        <Niveles niveles={niveles} cambia={setNiveles} regla={tipo === 'regla'} />
      )}
      {imagen && (
        <SubeImagen
          imagen={imagen}
          alSubir={(nueva) => setDestaca(nueva)}
          arco={false}
          estilo={{ width: 224, height: 128 }}
        />
      )}
      {esPortada && !imagen && destaca && (
        <Columna>
          <CampoLargo
            etiqueta="Lo que enseña, uno por línea"
            rows={4}
            value={destaca}
            onChange={(e) => setDestaca(e.target.value)}
          />
        </Columna>
      )}
    </VentanaDeWiki>
  )
}
