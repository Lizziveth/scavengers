import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { caminosDeClase, dePorNivel } from '../../lib/hoja/evolucion.ts'
import {
  experienciaHasta,
  NIVEL_MAXIMO,
  puntosDeStat,
  sumarExperiencia,
} from '../../lib/hoja/niveles.ts'
import { useOrigenes } from '../../lib/hoja/pedir.ts'
import type { Hoja, Recurso } from '../../lib/hoja/tipos.ts'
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
  const [principal, setPrincipal] = useState(hoja.ajustes.principal)
  const { data: todos = [] } = useOrigenes()
  const [fuera, setFuera] = useState<number[]>([])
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
  const caminos = caminosDeClase(
    { ...hoja, ajustes: { ...hoja.ajustes, principal } },
    todos,
  )
  const bases = new Map(caminos.map((c) => [c[0].slug, c[0].nombre]))
  const da = dePorNivel(caminos[0] ?? [], hoja.nivel, llega.nivel)
  const vida = vidaPuesta ?? da.HP
  const sp = spPuesto ?? da.SP
  const verbo = llega.nivel < hoja.nivel ? 'Bajar' : 'Subir'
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
        ajustes: { ...hoja.ajustes, principal },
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
    const bien = cambia
      ? `${hoja.nombre} ya es nivel ${llega.nivel}`
      : `${numero(gana)} de experiencia para ${hoja.nombre}`
    if (await haz(todas, bien)) cierra()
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
      {bases.size > 1 && (
        <Selector
          etiqueta="Clase que da la Vida y el SP"
          opciones={[...bases]}
          value={caminos[0][0].slug}
          onChange={(e) => setPrincipal(e.target.value)}
        />
      )}
      <Fila g={16}>
        <CampoNumero etiqueta="Vida que ganas" valor={vida} cambia={setVida} />
        <CampoNumero etiqueta={`${nombreSP} que ganas`} valor={sp} cambia={setSp} />
      </Fila>
      {da.faltan.length > 0 && (
        <p className="t-dato suave">
          En la wiki falta la Vida o el SP por nivel de {da.faltan.join(', ')}. Revisa
          los dos números.
        </p>
      )}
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
        <Boton tipo="primario" disabled={!gana && !vida && !sp} onClick={guarda}>
          {cambia ? `${verbo} a nivel ${llega.nivel}` : 'Sumar experiencia'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
