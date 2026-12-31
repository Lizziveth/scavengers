import { useState } from 'react'
import { leeDe } from '../../lib/campos.ts'
import { aBonos, deBonos } from '../../lib/mecanicas/bonos.ts'
import { useClasesYRazas } from '../../lib/mecanicas/pedir.ts'
import type { OrigenEntero } from '../../lib/mecanicas/tipos.ts'
import { aLineas, aParejas, deParejas } from '../../lib/pares.ts'
import { aSlug } from '../../lib/slug.ts'
import { useWiki } from '../../lib/wiki.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { SubeImagen } from '../../piezas/SubeImagen.tsx'
import { VentanaDeWiki } from '../../piezas/VentanaDeWiki.tsx'
const TITULOS = { clase: 'Nueva clase', raza: 'Nueva raza', poder: 'Nuevo poder' }
type Props = {
  cosa?: OrigenEntero
  tipo?: OrigenEntero['tipo']
  cierra: () => void
}
export function EditarOrigen({ cosa, tipo = cosa?.tipo ?? 'clase', cierra }: Props) {
  const { guarda, borra } = useWiki('origenes')
  const { data: origenes = [] } = useClasesYRazas()
  const [oculta, setOculta] = useState(cosa?.oculta ?? false)
  const [expandida, setExpandida] = useState(cosa?.expandida ?? false)
  const [imagen, setImagen] = useState(cosa?.imagen ?? null)
  const f = cosa?.ficha ?? {}
  const padres = origenes
    .filter((o) => o.tipo === tipo && o.id !== cosa?.id)
    .toSorted((a, b) => a.nombre.localeCompare(b.nombre, 'es'))
    .map((o) => [String(o.id), o.nombre] as const)
  async function alGuardar(campos: FormData) {
    const { texto, oNada, numero } = leeDe(campos)
    const nombre = texto('nombre')
    const lista = <T,>(x: T[]) => (x.length ? x : undefined)
    const bonos = aBonos(texto('bonos'))
    const ficha = {
      ...f,
      creador: texto('creador') || undefined,
      porNivel:
        numero('hp') || numero('sp')
          ? { HP: numero('hp'), SP: numero('sp') }
          : undefined,
      bonos: Object.keys(bonos).length ? bonos : undefined,
      requisitos: lista(aLineas(texto('requisitos'))),
      historia: lista(aLineas(texto('historia'))),
      datos: lista(aParejas(texto('datos'))),
      subrazas: lista(aParejas(texto('subrazas'))),
    }
    const datos = {
      slug: cosa?.slug ?? aSlug(nombre),
      tipo,
      nombre,
      nombre_en: oNada('nombre_en'),
      descripcion: oNada('descripcion'),
      padre_id: numero('padre') || null,
      otro_padre_id: numero('otro_padre') || null,
      nivel: numero('nivel'),
      orden: numero('orden'),
      ficha,
      imagen,
      expandida,
      oculta,
    }
    if (await guarda(cosa?.id ?? null, datos, nombre)) cierra()
  }
  return (
    <VentanaDeWiki
      titulo={cosa?.nombre ?? TITULOS[tipo]}
      cierra={cierra}
      guarda={alGuardar}
      oculta={{ valor: oculta, cambia: setOculta }}
      borra={
        cosa && {
          que: cosa.nombre,
          texto:
            'Se borran también sus habilidades y sus fits. Si alguien la lleva en ' +
            'su hoja, no se borra nada: quítala antes de ahí.',
          hazlo: async () => {
            if (await borra(cosa.id, cosa.nombre)) cierra()
          },
        }
      }
    >
      <Fila g={24} alinea="flex-end">
        <SubeImagen
          imagen={imagen}
          alSubir={setImagen}
          estilo={{ width: 112, height: 144 }}
        />
        <Columna g={16} llena>
          <CampoTexto
            etiqueta="Nombre"
            name="nombre"
            defaultValue={cosa?.nombre}
            required
          />
          <CampoTexto
            etiqueta="En inglés, si cambia"
            name="nombre_en"
            defaultValue={cosa?.nombre_en ?? ''}
          />
        </Columna>
      </Fila>
      <div className="mitades">
        <Selector
          key={`padre-${padres.length}`}
          etiqueta="Viene de"
          name="padre"
          vacio="De ninguna"
          opciones={padres}
          defaultValue={cosa?.padre_id ?? ''}
        />
        <Selector
          key={`otro-${padres.length}`}
          etiqueta="Y también de"
          name="otro_padre"
          vacio="De ninguna más"
          opciones={padres}
          defaultValue={cosa?.otro_padre_id ?? ''}
        />
        <CampoTexto
          etiqueta="Nivel en que se consigue"
          name="nivel"
          inputMode="numeric"
          defaultValue={cosa?.nivel ?? 0}
        />
        <CampoTexto
          etiqueta="Orden en la lista"
          name="orden"
          inputMode="numeric"
          defaultValue={cosa?.orden ?? origenes.length + 1}
        />
        <CampoTexto
          etiqueta="Vida por nivel"
          name="hp"
          inputMode="numeric"
          defaultValue={f.porNivel?.HP ?? ''}
        />
        <CampoTexto
          etiqueta="SP por nivel"
          name="sp"
          inputMode="numeric"
          defaultValue={f.porNivel?.SP ?? ''}
        />
      </div>
      <CampoLargo
        etiqueta="Una o dos frases que la describan"
        name="descripcion"
        rows={2}
        defaultValue={cosa?.descripcion ?? ''}
      />
      <CampoLargo
        etiqueta="Lo que suma al conseguirla, uno por línea. STR: +50"
        name="bonos"
        rows={3}
        defaultValue={deBonos(f.bonos)}
      />
      <CampoLargo
        etiqueta="Requisitos, uno por línea"
        name="requisitos"
        rows={3}
        defaultValue={f.requisitos?.join('\n')}
      />
      <CampoLargo
        etiqueta="Su historia, un párrafo por línea"
        name="historia"
        rows={5}
        defaultValue={f.historia?.join('\n')}
      />
      {tipo === 'raza' && (
        <>
          <CampoLargo
            etiqueta="Datos, uno por línea. Visión: Oscuridad, 70 pies"
            name="datos"
            rows={4}
            defaultValue={deParejas(f.datos)}
          />
          <CampoLargo
            etiqueta="Subrazas, una por línea. Nombre: qué la distingue"
            name="subrazas"
            rows={4}
            defaultValue={deParejas(f.subrazas)}
          />
        </>
      )}
      <Fila g={16}>
        <Interruptor
          nombre="La ha creado un jugador"
          encendido={expandida}
          cambia={setExpandida}
        />
        La ha creado un jugador
      </Fila>
      {expandida && (
        <CampoTexto
          etiqueta="Quién la ha creado"
          name="creador"
          defaultValue={f.creador}
        />
      )}
    </VentanaDeWiki>
  )
}
