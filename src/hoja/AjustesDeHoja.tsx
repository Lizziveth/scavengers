import { useState, type ReactNode } from 'react'
import { useNavigate } from 'react-router'
import { useSWRConfig } from 'swr'
import { useAvisar } from '../lib/avisos.ts'
import type { Borrador } from '../lib/hoja/borrador.ts'
import { SIGLAS, type Hoja, type Recurso } from '../lib/hoja/tipos.ts'
import { caminosDeClase, esAutomatica } from '../lib/hoja/evolucion.ts'
import { useOrigenes } from '../lib/hoja/pedir.ts'
import { useQuien } from '../lib/quien.ts'
import { supabase } from '../lib/supabase.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Grupo } from '../piezas/Grupo.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { CampoNumero } from '../piezas/Numero.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { FaltaEnMecanicas } from './ventanas/BonosDeClase.tsx'
type Props = {
  hoja: Hoja
  cambia: (cambios: Borrador) => void
  bases: boolean
  cambiaBases: (abiertas: boolean) => void
}
const VACIO: Recurso = { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 }
const PARTES = [
  ['base', 'Base'],
  ['nivel', 'Por nivel'],
  ['evo', 'Evo'],
  ['extra', 'Extra'],
] as const
const ATAQUES = [
  ['propio', 'Suman solo su base y el equipo'],
  ['sigue', 'Siguen a STR e INT'],
] as const
function Bloque({ titulo, children }: { titulo: string; children: ReactNode }) {
  return (
    <Columna g={8}>
      <h3 className="t-subtitulo">{titulo}</h3>
      <div className="rejilla-de-ajustes">{children}</div>
    </Columna>
  )
}
function Opcion(p: { texto: string; si: boolean; cambia: (si: boolean) => void }) {
  return (
    <Fila g={16} reparte="space-between" style={{ minHeight: 40 }}>
      <span>{p.texto}</span>
      <Interruptor nombre={p.texto} encendido={p.si} cambia={p.cambia} />
    </Fila>
  )
}
function Borrar({ hoja }: { hoja: Hoja }) {
  const [preguntando, setPreguntando] = useState(false)
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  const navega = useNavigate()
  async function borra() {
    const { error, count } = await supabase
      .from('personajes')
      .delete({ count: 'exact' })
      .eq('id', hoja.id)
    if (error || !count) {
      return avisar({ tipo: 'mal', texto: `No se ha borrado ${hoja.nombre}` })
    }
    mutate('personajes')
    avisar({ tipo: 'bien', texto: `${hoja.nombre} borrado` })
    navega('/personajes', { state: { borrado: true } })
  }
  return (
    <>
      <Boton onClick={() => setPreguntando(true)}>Borrar personaje</Boton>
      {preguntando && (
        <Confirmar
          titulo={`Borrar ${hoja.nombre}`}
          texto="Se borran su hoja, su inventario y sus notas. No se puede deshacer."
          boton="Borrar personaje"
          confirma={borra}
          cierra={() => setPreguntando(false)}
        />
      )}
    </>
  )
}
export function AjustesDeHoja({ hoja, cambia, bases, cambiaBases }: Props) {
  const { esGM } = useQuien()
  const { data: todos = [] } = useOrigenes()
  const principal = caminosDeClase(hoja, todos)[0]
  const { ajustes: a, recursos } = hoja
  const deRecurso = (que: 'vida' | 'sp', nombre: string) => {
    const r = { ...VACIO, ...recursos[que] }
    return PARTES.map(([parte, texto]) => (
      <CampoNumero
        key={parte}
        etiqueta={`${nombre}, ${texto.toLowerCase()}`}
        valor={r[parte]}
        cambia={(n) =>
          cambia({ recursos: { ...recursos, [que]: { ...r, [parte]: n } } })
        }
      />
    ))
  }
  const deAjuste = (
    clave: 'aspd' | 'movimiento' | 'critico' | 'multiplicadorDeDado',
    etiqueta: string,
  ) => (
    <CampoNumero
      etiqueta={etiqueta}
      valor={a[clave] ?? 0}
      cambia={(n) => cambia({ ajustes: { [clave]: n } })}
    />
  )
  const sp = recursos.sp?.nombre ?? 'SP'
  return (
    <Grupo titulo="Ajustes de la hoja" recuento="Vida, dados y permisos">
      <Columna g={32} style={{ padding: '16px 0' }}>
        <Bloque titulo="Nombre y reglas propias">
          <CampoTexto
            etiqueta="Título, el de su tarjeta"
            value={hoja.titulo ?? ''}
            onChange={(e) => cambia({ titulo: e.target.value || null })}
          />
          <CampoTexto
            etiqueta="Cómo llamas al SP"
            value={sp}
            onChange={(e) =>
              cambia({
                recursos: {
                  ...recursos,
                  sp: { ...VACIO, ...recursos.sp, nombre: e.target.value },
                },
              })
            }
          />
          <Selector
            etiqueta="ATK y MATK"
            opciones={ATAQUES}
            value={a.ataque ?? 'propio'}
            onChange={(e) =>
              cambia({ ajustes: { ataque: e.target.value as 'propio' | 'sigue' } })
            }
          />
          <CampoTexto
            etiqueta="Nota bajo la tabla"
            value={a.notaDeStats ?? ''}
            onChange={(e) => cambia({ ajustes: { notaDeStats: e.target.value } })}
          />
        </Bloque>
        {esAutomatica(hoja, principal) && <FaltaEnMecanicas pasos={principal} />}
        <Bloque titulo="Vida">{deRecurso('vida', 'Vida')}</Bloque>
        <Bloque titulo={sp}>{deRecurso('sp', sp)}</Bloque>
        <Bloque titulo="Combate">
          {deAjuste('aspd', 'ASPD')}
          {deAjuste('movimiento', 'Movimiento')}
          {deAjuste('critico', 'Crítico, en %')}
          {deAjuste('multiplicadorDeDado', 'Multiplicador de dado')}
        </Bloque>
        <Bloque titulo="Multiplicador de cada estadística">
          {SIGLAS.map((s) => (
            <CampoNumero
              key={s}
              etiqueta={s}
              valor={hoja.stats[s]?.factor ?? 1}
              cambia={(factor) => {
                const p = { base: 0, nivel: 0, evo: 0, bonos: 0, ...hoja.stats[s] }
                cambia({ stats: { ...hoja.stats, [s]: { ...p, factor } } })
              }}
            />
          ))}
        </Bloque>
        <Columna g={8}>
          <Opcion texto="Cambiar las bases" si={bases} cambia={cambiaBases} />
          <Opcion
            texto="Retirado: sale de la lista de activos"
            si={!!a.retirado}
            cambia={(retirado) => cambia({ ajustes: { retirado } })}
          />
          <Opcion
            texto="Oculta: solo la ven su jugador y el GM"
            si={hoja.oculta}
            cambia={(oculta) => cambia({ oculta })}
          />
          {esGM && (
            <Opcion
              texto="Es un NPC"
              si={hoja.es_npc}
              cambia={(es_npc) => cambia({ es_npc })}
            />
          )}
        </Columna>
        <div>
          <Borrar hoja={hoja} />
        </div>
      </Columna>
    </Grupo>
  )
}
