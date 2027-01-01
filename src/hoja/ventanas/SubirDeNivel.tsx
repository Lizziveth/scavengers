import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import {
  atrasados,
  caminosDeClase,
  dePorNivel,
  evolucionesDe,
  sumaBonos,
} from '../../lib/hoja/evolucion.ts'
import {
  experienciaHasta,
  NIVEL_MAXIMO,
  puntosDeStat,
  sumarExperiencia,
} from '../../lib/hoja/niveles.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import { tramosDe } from '../../lib/hoja/constitucion.ts'
import type { Hoja, Origen, Recurso } from '../../lib/hoja/tipos.ts'
import { numero } from '../../lib/numeros.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Filtros } from '../../piezas/Filtro.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
import { BonosDeClase, FaltaEnMecanicas } from './BonosDeClase.tsx'
const TODAVIA_NO = 'no'
const MODOS = { nivel: 'Elegir el nivel', xp: 'Sumar experiencia' }
const conSigno = (n: number) => (n < 0 ? numero(n) : `+${numero(n)}`)
const VACIO: Recurso = { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 }
const con = (r: Recurso = VACIO, gana: number): Recurso => ({
  ...r,
  nivel: r.nivel + gana,
  ahora: Math.max(0, r.ahora + gana),
})
export function SubirDeNivel({ hoja, cierra }: { hoja: Hoja; cierra: () => void }) {
  const { haz } = useAcciones(hoja)
  const [modo, setModo] = useState<keyof typeof MODOS>('nivel')
  const [destino, setDestino] = useState(Math.min(hoja.nivel + 1, NIVEL_MAXIMO))
  const [sumada, setSumada] = useState(0)
  /** null: lo que dice la wiki. Un número: lo que se ha escrito */
  const [vidaPuesta, setVida] = useState<number | null>(null)
  const [spPuesto, setSp] = useState<number | null>(null)
  const { data: todos = [] } = useOrigenes()
  const [fuera, setFuera] = useState<number[]>([])
  /** En qué se convierte cada clase: { archer: 'hunter' } */
  const [evos, setEvos] = useState<Record<string, string>>({})
  const { recursos } = hoja
  const nombreSP = recursos.sp?.nombre ?? 'SP'
  const xp = recursos.xp ?? 0
  const elegido = Math.min(Math.max(1, Math.round(destino)), NIVEL_MAXIMO)
  // Al elegir el nivel, la experiencia es la justa para llegar a él
  const justa =
    elegido === hoja.nivel
      ? 0
      : experienciaHasta(elegido) - experienciaHasta(hoja.nivel) - xp
  const gana = modo === 'nivel' ? justa : sumada
  const llega = sumarExperiencia(hoja.nivel, xp, gana)
  const puntos = puntosDeStat(llega.nivel) - puntosDeStat(hoja.nivel)
  const cambia = llega.nivel !== hoja.nivel
  const caminos = caminosDeClase(hoja, todos)
  const principal = caminos[0] ?? []
  /** Sigue las evoluciones elegidas: de Archer a Hunter, de Hunter a Sniper… */
  function crece(antes: Origen[], era: number, nivel: number) {
    const pasos = [...antes]
    const preguntas: { de: Origen; opciones: Origen[]; elegida: string }[] = []
    while (pasos.length && nivel >= era) {
      const de = pasos[pasos.length - 1]
      const opciones = evolucionesDe(de, nivel, todos)
      if (!opciones.length) break
      // Si ya podía y no lo hizo, no se le obliga a decidir
      const podia = de === antes.at(-1) && evolucionesDe(de, era, todos).length > 0
      const elegida = evos[de.slug] ?? (podia ? TODAVIA_NO : '')
      const nueva = opciones.find((o) => o.slug === elegida)
      const valida = nueva || elegida === TODAVIA_NO ? elegida : ''
      preguntas.push({ de, opciones, elegida: valida })
      if (!nueva) break
      pasos.push(nueva)
    }
    return { antes, pasos, preguntas, evoluciona: pasos.length > antes.length }
  }
  // La principal evoluciona con el nivel del personaje. Las demás, con el suyo
  const crecen = caminos.map((c, i) => {
    const suya = hoja.origenes.find((o) => o.origen.id === c.at(-1)?.id)
    if (!i || !suya) return crece(c, hoja.nivel, llega.nivel)
    const sube = !fuera.includes(suya.origen.id)
    const { nivel } = sumarExperiencia(suya.nivel, suya.experiencia, sube ? gana : 0)
    return crece(c, suya.nivel, nivel)
  })
  const preguntas = crecen.flatMap((c) => c.preguntas)
  const evolucionan = crecen.filter((c) => c.evoluciona)
  const suya = crecen[0]
  const pasos = suya?.pasos ?? []
  const nuevos = pasos.slice(principal.length)
  const tarde = nuevos.length ? atrasados(hoja, principal, pasos) : { HP: 0, SP: 0 }
  const recuenta = tarde.HP !== 0 || tarde.SP !== 0
  const da = dePorNivel(pasos, hoja.nivel, llega.nivel)
  const { tramos } = recuenta ? dePorNivel(pasos, 1, llega.nivel) : da
  const vida = vidaPuesta ?? da.HP + tarde.HP
  const sp = spPuesto ?? da.SP + tarde.SP
  const [guardando, setGuardando] = useState(false)
  const verbo = llega.nivel < hoja.nivel ? 'Bajar' : 'Subir'
  const clases = hoja.origenes.filter((o) => o.origen.tipo !== 'poder')
  async function guarda() {
    const conBonos = nuevos.length ? sumaBonos(hoja, principal, pasos) : hoja
    const deLaHoja = (h: Pick<Hoja, 'nivel' | 'stats' | 'recursos' | 'ajustes'>) =>
      supabase
        .from('personajes')
        .update({
          nivel: h.nivel,
          stats: h.stats,
          recursos: h.recursos,
          ajustes: h.ajustes,
        })
        .eq('id', hoja.id)
    const nueva = {
      ...conBonos,
      nivel: llega.nivel,
      // Los puntos de CNS que ya tenía se quedan en el tramo en que los puso
      ajustes: { ...conBonos.ajustes, constitucion: tramosDe(hoja) },
      recursos: {
        ...conBonos.recursos,
        xp: llega.xp,
        vida: con(conBonos.recursos.vida, vida),
        sp: con(conBonos.recursos.sp, sp),
      },
    }
    const deLasClases = () =>
      clases
        .filter((c) => !fuera.includes(c.origen.id))
        .map((c) => {
          const { nivel, xp } = sumarExperiencia(c.nivel, c.experiencia, gana)
          return supabase
            .from('personaje_origenes')
            .update({ nivel, experiencia: xp })
            .match({ personaje_id: hoja.id, origen_id: c.origen.id })
        })
    /** Los números, el nivel de cada clase y, al final, en qué se convierte */
    async function todo() {
      const puesta = await deLaHoja(nueva)
      if (puesta.error) return puesta
      const mal = (await Promise.all(deLasClases())).find((x) => x.error)
      if (mal) return mal
      for (const c of evolucionan) {
        const { error } = await supabase.rpc('anadir_origen', {
          hoja: hoja.id,
          nuevo: c.pasos.at(-1)?.id,
        })
        if (error) return { error }
      }
      return { error: null }
    }
    const nombres = evolucionan.map((c) => c.pasos.at(-1)?.nombre).join(' y ')
    const bien = cambia
      ? `${hoja.nombre} ya es nivel ${llega.nivel}${nombres && ` y evoluciona a ${nombres}`}`
      : nombres
        ? `${hoja.nombre} evoluciona a ${nombres}`
        : `${numero(gana)} de experiencia para ${hoja.nombre}`
    setGuardando(true)
    if (await haz(todo(), bien)) cierra()
    setGuardando(false)
  }
  return (
    <Ventana titulo="Subir de nivel" cierra={cierra}>
      <Filtros nombre="Cómo subir" opciones={MODOS} elegido={modo} elige={setModo} />
      {modo === 'nivel' ? (
        <CampoNumero
          etiqueta="Nivel al que llega"
          valor={destino}
          cambia={setDestino}
          error={destino > NIVEL_MAXIMO ? `El máximo es ${NIVEL_MAXIMO}` : undefined}
        />
      ) : (
        <CampoNumero etiqueta="Experiencia ganada" valor={sumada} cambia={setSumada} />
      )}
      {preguntas.map(({ de, opciones, elegida }) => (
        <Selector
          key={de.slug}
          etiqueta={`¿A qué evoluciona ${de.nombre}?`}
          vacio="Elige la evolución"
          opciones={[
            ...opciones.map((o) => [o.slug, `${o.nombre}, nivel ${o.nivel}`] as const),
            [TODAVIA_NO, 'Todavía no evoluciona'],
          ]}
          value={elegida}
          onChange={(e) => {
            setEvos({ ...evos, [de.slug]: e.target.value })
            setVida(null)
            setSp(null)
          }}
        />
      ))}
      <Fila g={16}>
        <CampoNumero etiqueta="Vida que ganas" valor={vida} cambia={setVida} />
        <CampoNumero etiqueta={`${nombreSP} que ganas`} valor={sp} cambia={setSp} />
      </Fila>
      {caminos.length > 1 && (
        <p className="t-dato suave">
          Los da {principal.at(-1)?.nombre}, la clase principal.
        </p>
      )}
      {tramos.length > 0 && (
        <div>
          {recuenta && (
            <p className="t-dato suave">Se vuelven a contar los niveles desde el 1:</p>
          )}
          {tramos.map(([o, t]) => (
            <p key={o.id} className="t-dato suave">
              {o.nombre}, {t.niveles} {t.niveles === 1 ? 'nivel' : 'niveles'}:{' '}
              {numero(t.HP)} × {t.niveles} de Vida, {numero(t.SP)} × {t.niveles} de{' '}
              {nombreSP}
            </p>
          ))}
        </div>
      )}
      <BonosDeClase pasos={nuevos} />
      <FaltaEnMecanicas
        pasos={pasos.filter((o) => nuevos.includes(o) || tramos.some(([t]) => t === o))}
      />
      <Columna g={8}>
        <Dato nombre="Nivel">
          {cambia ? `${hoja.nivel} → ${llega.nivel}` : hoja.nivel}
        </Dato>
        {modo === 'nivel' && <Dato nombre="Experiencia">{conSigno(gana)}</Dato>}
        <Dato nombre="Puntos de stat">
          <span className={puntos ? 'c-runa' : ''}>{conSigno(puntos)}</span>
        </Dato>
      </Columna>
      {clases.length > 0 && (
        <Columna g={8}>
          <p className="t-dato suave">También cambian</p>
          {clases.map(({ origen, nivel, experiencia }) => {
            const nuevo = sumarExperiencia(nivel, experiencia, gana).nivel
            const sube = !fuera.includes(origen.id)
            return (
              <Fila key={origen.id} g={16}>
                <Interruptor
                  nombre={origen.nombre}
                  encendido={sube}
                  cambia={(si) =>
                    setFuera(
                      si ? fuera.filter((x) => x !== origen.id) : [...fuera, origen.id],
                    )
                  }
                />
                <span style={{ flex: 1 }}>{origen.nombre}</span>
                <span className="suave">
                  {sube && nuevo !== nivel ? `${nivel} → ${nuevo}` : `Nivel ${nivel}`}
                </span>
              </Fila>
            )
          })}
        </Columna>
      )}
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton
          tipo="primario"
          cargando={guardando && 'Guardando…'}
          disabled={
            preguntas.some((q) => !q.elegida) ||
            (!gana && !vida && !sp && !evolucionan.length)
          }
          onClick={guarda}
        >
          {cambia
            ? `${verbo} a nivel ${llega.nivel}`
            : gana || !evolucionan.length
              ? 'Sumar experiencia'
              : 'Evolucionar'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
