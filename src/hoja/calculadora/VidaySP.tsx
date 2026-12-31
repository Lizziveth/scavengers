import { useState } from 'react'
import type { Calculadora } from '../../lib/calculadora/useCalculadora.ts'
import { barraDe, cambiar, type Barra as Cual } from '../../lib/calculadora/vida.ts'
import type { Atajo } from '../../lib/hoja/tipos.ts'
import { conSigno, numero } from '../../lib/numeros.ts'
import { Barra } from '../../piezas/Barra.tsx'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { Filtro } from '../../piezas/Filtro.tsx'
import { CampoNumero } from '../../piezas/Numero.tsx'
import { Selector } from '../../piezas/Selector.tsx'
const EN = [
  ['max', '% del máximo'],
  ['ahora', '% de lo que hay'],
  ['puntos', 'Puntos'],
] as const
type En = (typeof EN)[number][0]
export function VidaYSP({ c }: { c: Calculadora }) {
  const sp = c.hoja.recursos.sp?.nombre ?? 'SP'
  const { vida = [], sp: suyos = [] } = c.hoja.ajustes.atajos ?? {}
  const letra = ['NE', 'EN'].includes(sp) ? 'a' : 'o'
  return (
    <section>
      <h2 className="t-subtitulo">Vida y {sp}</h2>
      <div className="dos-mitades">
        <Recurso
          c={c}
          cual="vida"
          nombre="Vida"
          etiqueta="Curación o gasto"
          empieza={10}
          atajos={vida}
        />
        <Recurso
          c={c}
          cual="sp"
          nombre={sp}
          etiqueta={`${sp} recibid${letra} o gastad${letra}`}
          empieza={20}
          atajos={suyos}
        />
      </div>
    </section>
  )
}
type Props = {
  c: Calculadora
  cual: Cual
  nombre: string
  etiqueta: string
  empieza: number
  atajos: Atajo[]
}
function Recurso({ c, cual, nombre, etiqueta, empieza, atajos }: Props) {
  const [n, setN] = useState(empieza)
  const [en, setEn] = useState<En>('max')
  const { ahora, max } = barraDe(c.combate, cual)
  const puntos = Math.round(
    en === 'puntos' ? n : ((en === 'max' ? max : ahora) * n) / 100,
  )
  function aplica(cuantos: number, por = '') {
    const queda = Math.min(max, Math.max(0, ahora + cuantos))
    c.gasta(
      cambiar(c.hoja, c.combate, cual, cuantos),
      `${nombre}, de ${numero(ahora)} a ${numero(queda)}${por}`,
    )
  }
  return (
    <Columna g={16} style={{ minWidth: 0 }}>
      <Barra tamano="grande" tipo={cual} nombre={nombre} ahora={ahora} max={max} />
      <Fila g={8} alinea="flex-end">
        <div style={{ flex: 1, minWidth: 0 }}>
          <CampoNumero
            etiqueta={etiqueta}
            valor={n}
            cambia={(x) => setN(Math.max(0, x))}
          />
        </div>
        <div style={{ width: 160 }}>
          <Selector
            etiqueta="En"
            opciones={EN}
            value={en}
            onChange={(e) => setEn(e.target.value as En)}
          />
        </div>
      </Fila>
      <div className="mitades" style={{ gap: 8 }}>
        <Boton
          aria-label={`Restar ${numero(puntos)} de ${nombre}`}
          disabled={!puntos}
          onClick={() => aplica(-puntos)}
        >
          Restar {numero(puntos)}
        </Boton>
        <Boton
          aria-label={`Sumar ${numero(puntos)} de ${nombre}`}
          disabled={!puntos}
          onClick={() => aplica(puntos)}
        >
          Sumar {numero(puntos)}
        </Boton>
      </div>
      {atajos.length > 0 && (
        <Fila g={8} style={{ flexWrap: 'wrap' }}>
          {atajos.map(([de, porciento]) => (
            <Filtro
              key={de}
              alPulsar={() => aplica(Math.round((max * porciento) / 100), `, ${de}`)}
            >
              {de}, {conSigno(porciento)} %
            </Filtro>
          ))}
        </Fila>
      )}
    </Columna>
  )
}
