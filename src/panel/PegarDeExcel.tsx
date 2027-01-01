import { useState } from 'react'
import { aFila, leePegado } from '../lib/excel.ts'
import { sinTildes } from '../lib/formulas/piezas.ts'
import { useClasesYRazas, useHabilidadesDeWiki } from '../lib/mecanicas/pedir.ts'
import { aSlug } from '../lib/slug.ts'
import { useWiki } from '../lib/wiki.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna } from '../piezas/Caja.tsx'
import { CampoLargo } from '../piezas/Campo.tsx'
import { PieDeVentana, Ventana } from '../piezas/Ventana.tsx'
type Lista = { titulo: string; lineas: string[] }
function Lineas({ titulo, lineas }: Lista) {
  if (!lineas.length) return null
  return (
    <Columna g={4}>
      <b className="t-boton">{titulo}</b>
      {lineas.slice(0, 8).map((linea) => (
        <span key={linea}>{linea}</span>
      ))}
      {lineas.length > 8 && <span className="suave">Y {lineas.length - 8} más.</span>}
    </Columna>
  )
}
/** Muchas habilidades de golpe, copiadas de una hoja de cálculo */
export function PegarDeExcel({ cierra }: { cierra: () => void }) {
  const { data: origenes } = useClasesYRazas()
  const { data: habilidades } = useHabilidadesDeWiki()
  const clasesDe = useWiki('origenes')
  const { guarda } = useWiki('habilidades')
  const [pegado, setPegado] = useState('')
  const [cargando, setCargando] = useState(false)
  const leido = leePegado(pegado, origenes ?? [], habilidades ?? [])
  const { bien, clases, mal, avisos } = leido
  const cuantas = bien.length === 1 ? '1 habilidad' : `${bien.length} habilidades`
  async function carga() {
    setCargando(true)
    const idDe = new Map(origenes?.map((o) => [sinTildes(o.nombre), o.id]))
    for (const nombre of clases) {
      const datos = { tipo: 'clase', slug: aSlug(nombre), nombre }
      const nueva = await clasesDe.guarda(null, datos, nombre)
      if (!nueva) return setCargando(false)
      idDe.set(sinTildes(nombre), nueva.id)
    }
    const filas = bien.map((h) => aFila(h, idDe.get(sinTildes(h.clase))!))
    if (await guarda(null, filas, cuantas, `Cargadas: ${cuantas}`)) return cierra()
    setCargando(false)
  }
  return (
    <Ventana titulo="Pegar desde Excel" cierra={cierra} ancho={720}>
      <p className="suave">
        Seis columnas, en este orden: clase, nombre, tipo, qué hace, coste y fórmula.
        Las dos últimas pueden ir vacías. Selecciona las filas en Excel, cópialas y
        pégalas aquí.
      </p>
      <CampoLargo
        etiqueta="Filas copiadas"
        rows={6}
        value={pegado}
        spellCheck={false}
        onChange={(e) => setPegado(e.target.value)}
      />
      <Lineas titulo="Clases nuevas, que se crean" lineas={clases} />
      <Lineas titulo="Se cargan sin fórmula" lineas={avisos} />
      <Lineas titulo="No se cargan" lineas={mal} />
      <PieDeVentana>
        <Boton onClick={cierra}>Cancelar</Boton>
        <Boton
          tipo="primario"
          disabled={!bien.length || !origenes || !habilidades || cargando}
          onClick={carga}
        >
          {bien.length ? `Cargar ${cuantas}` : 'Cargar'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
