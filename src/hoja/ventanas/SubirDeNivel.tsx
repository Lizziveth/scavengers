import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { puntosDeStat, sumarExperiencia } from '../../lib/hoja/niveles.ts'
import type { Hoja, Recurso } from '../../lib/hoja/tipos.ts'
import { numero } from '../../lib/numeros.ts'
import { supabase } from '../../lib/supabase.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const VACIO: Recurso = { ahora: 0, base: 0, nivel: 0, evo: 0, extra: 0 }
const con = (r: Recurso = VACIO, gana: number): Recurso => ({
  ...r,
  nivel: r.nivel + gana,
  ahora: r.ahora + gana,
})
export function SubirDeNivel({ hoja, cierra }: { hoja: Hoja; cierra: () => void }) {
  const { haz } = useAcciones(hoja)
  const [gana, setGana] = useState(0)
  const [vida, setVida] = useState(0)
  const [sp, setSp] = useState(0)
  const [fuera, setFuera] = useState<number[]>([])
  const { recursos } = hoja
  const nombreSP = recursos.sp?.nombre ?? 'SP'
  const llega = sumarExperiencia(hoja.nivel, recursos.xp ?? 0, gana)
  const puntos = puntosDeStat(llega.nivel) - puntosDeStat(hoja.nivel)
  const suben = llega.nivel > hoja.nivel
  const clases = hoja.origenes.filter((o) => o.origen.tipo !== 'poder')
  async function guarda() {
    const deLaHoja = supabase
      .from('personajes')
      .update({
        nivel: llega.nivel,
        recursos: {
          ...recursos,
          xp: llega.xp,
          vida: con(recursos.vida, vida),
          sp: con(recursos.sp, sp),
        },
      })
      .eq('id', hoja.id)
    const deLasClases = clases
      .filter((c) => !fuera.includes(c.origen.id))
      .map((c) => {
        const { nivel, xp } = sumarExperiencia(c.nivel, c.experiencia, gana)
        return supabase
          .from('personaje_origenes')
          .update({ nivel, experiencia: xp })
          .match({ personaje_id: hoja.id, origen_id: c.origen.id })
      })
    const todas = Promise.all([deLaHoja, ...deLasClases]).then((r) => ({
      error: r.find((x) => x.error)?.error ?? null,
    }))
    const bien = suben
      ? `${hoja.nombre} sube a nivel ${llega.nivel}`
      : `${numero(gana)} de experiencia para ${hoja.nombre}`
    if (await haz(todas, bien)) cierra()
  }
  return (
    <Ventana titulo="Subir de nivel" cierra={cierra}>
      <CampoNumero etiqueta="Experiencia ganada" valor={gana} cambia={setGana} />
      <Fila g={16}>
        <CampoNumero etiqueta="Vida que ganas" valor={vida} cambia={setVida} />
        <CampoNumero etiqueta={`${nombreSP} que ganas`} valor={sp} cambia={setSp} />
      </Fila>
      <Columna g={8}>
        <Dato nombre="Nivel">
          {suben ? `${hoja.nivel} → ${llega.nivel}` : hoja.nivel}
        </Dato>
        <Dato nombre="Puntos de stat">
          <span className={puntos ? 'c-runa' : ''}>+{numero(puntos)}</span>
        </Dato>
      </Columna>
      {clases.length > 0 && (
        <Columna g={8}>
          <p className="t-dato suave">También suben</p>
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
                  {sube && nuevo > nivel ? `${nivel} → ${nuevo}` : `Nivel ${nivel}`}
                </span>
              </Fila>
            )
          })}
        </Columna>
      )}
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton tipo="primario" disabled={!gana && !vida && !sp} onClick={guarda}>
          {suben ? `Subir a nivel ${llega.nivel}` : 'Sumar experiencia'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
