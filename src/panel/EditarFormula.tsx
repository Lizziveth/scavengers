import { useState } from 'react'
import { useSWRConfig } from 'swr'
import { useAvisar } from '../lib/avisos.ts'
import { porDadoDe, useTramosDeDado } from '../lib/calculadora/dadosPorNivel.ts'
import { calcular } from '../lib/formulas/calcular.ts'
import { comoSePide, conMayuscula, esDado, probar } from '../lib/formulas/probar.ts'
import { usePersonajes } from '../lib/hoja/lista.ts'
import { useHoja } from '../lib/hoja/pedir.ts'
import { valoresDe } from '../lib/hoja/valores.ts'
import { completar, type Pendiente } from '../lib/mecanicas/formulas.ts'
import { numero } from '../lib/numeros.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Chip } from '../piezas/Etiqueta.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { CampoNumero } from '../piezas/Numero.tsx'
import { Panel } from '../piezas/Panel.tsx'
import { Selector } from '../piezas/Selector.tsx'
export function EditarFormula({ h, cierra }: { h: Pendiente; cierra: () => void }) {
  const { mutate } = useSWRConfig()
  const avisar = useAvisar()
  useTramosDeDado()
  const { data: personajes = [] } = usePersonajes()
  const conDatos = personajes.filter((p) => Object.keys(p.stats).length)
  const [slug, setSlug] = useState('katherine')
  const { data: hoja } = useHoja(slug)
  const [formula, setFormula] = useState('')
  const [critico, setCritico] = useState(h.critico)
  const [datos, setDatos] = useState<Record<string, number>>({})
  const prueba = formula.trim() ? probar(formula) : null
  const pide = prueba?.bien ? prueba.pide : []
  const valor = (x: string) => datos[x] ?? (x === 'dados' ? 0 : 1)
  let resultado = '—'
  if (prueba?.bien && hoja) {
    const escritos = Object.fromEntries(pide.map((x) => [x, valor(x)]))
    try {
      const porDado = porDadoDe(hoja.nivel)
      const todos = { ...valoresDe(hoja), ...escritos }
      resultado = numero(calcular(prueba.arbol, todos, porDado))
    } catch (error) {
      resultado = error instanceof Error ? error.message : '—'
    }
  }
  async function guarda(nueva: string | null) {
    if (!(await completar(h.id, nueva, critico))) {
      return avisar({ tipo: 'mal', texto: `No se ha guardado ${h.nombre}` })
    }
    mutate('formulas-pendientes')
    mutate((clave) => Array.isArray(clave) && clave[0] === 'habilidades')
    const texto = nueva ? `${h.nombre} tiene fórmula` : `${h.nombre} no lleva fórmula`
    avisar({ tipo: 'bien', texto })
    cierra()
  }
  return (
    <Panel
      titulo={h.nombre}
      nota={h.origen.nombre}
      cierra={cierra}
      ancho={560}
      pie={
        <>
          <Boton onClick={() => guarda(null)}>No lleva fórmula</Boton>
          <Fila g={8} llena reparte="flex-end">
            <Boton onClick={cierra}>Cancelar</Boton>
            <Boton
              tipo="primario"
              disabled={!prueba?.bien}
              onClick={() => guarda(formula.trim())}
            >
              Guardar fórmula
            </Boton>
          </Fila>
        </>
      }
    >
      <Chip tipo={h.tipo} />
      <p style={{ whiteSpace: 'pre-line' }}>{h.efecto}</p>
      <CampoTexto
        etiqueta="Fórmula"
        value={formula}
        placeholder="(STR + 1D10) × enemigos"
        error={prueba && !prueba.bien ? prueba.error : undefined}
        onChange={(e) => setFormula(e.target.value)}
        autoFocus
      />
      <p className="t-dato suave">
        Vale STR, AGI, DEX, CNS, INT, LCK, CHR, SAB, ATK, MATK, MAYOR, SEGUNDA, HP, SP,
        NIVEL y dados como 1D10. Cualquier otra palabra se pregunta al lanzarla.
      </p>
      <Fila g={16}>
        <Interruptor
          nombre="Puede ser crítico"
          encendido={critico}
          cambia={setCritico}
        />
        <span>Puede ser crítico</span>
      </Fila>
      <Columna g={16} className="hundida">
        <Selector
          etiqueta="Probar con"
          opciones={conDatos.map((p) => [p.slug, p.nombre] as const)}
          value={slug}
          onChange={(e) => setSlug(e.target.value)}
        />
        {pide.map((x) => (
          <CampoNumero
            key={x}
            etiqueta={`${conMayuscula(x)}. ${comoSePide(x)}`}
            valor={valor(x)}
            cambia={(n) => setDatos({ ...datos, [x]: esDado(x) ? Math.max(1, n) : n })}
          />
        ))}
        <Fila reparte="space-between" alinea="baseline">
          <span className="suave">Base, sin modificadores</span>
          <output className="t-numero-fila">{resultado}</output>
        </Fila>
      </Columna>
    </Panel>
  )
}
