import type { ReactNode } from 'react'
import type { Bonos as Datos } from '../lib/hoja/tipos.ts'
import { listaDeBonos } from '../lib/mecanicas/bonos.ts'
import { rutaDe } from '../lib/mecanicas/ruta.ts'
import { CATEGORIAS, type Categoria, type Entrada } from '../lib/mecanicas/tipos.ts'
import { conSigno } from '../lib/numeros.ts'
import { enLista, sinMarcas } from '../lib/texto.ts'
import { TIPOS, type TipoDeHabilidad } from '../lib/tipos.ts'
import { Fila } from './Caja.tsx'
import { EnlaceRosa } from './Enlace.tsx'
import { Esquinas } from './Esquinas.tsx'
import { Badge, Bono } from './Etiqueta.tsx'
import './VistaPrevia.css'
const junta = (...partes: (string | false | null | undefined)[]) =>
  partes.filter(Boolean).join(', ')
/** De qué color es la banda, qué dice debajo del nombre y adónde lleva */
function presenta(e: Entrada): [color: string, debajo: string, enlace: string] {
  const { detalle, nombre, color } = e
  switch (e.tipo) {
    case 'estado': {
      const [texto, gema] = CATEGORIAS[(color ?? 'debuff') as Categoria]
      return [gema, junta(texto, detalle), `Ver ${nombre}`]
    }
    case 'habilidad': {
      const tipo = (color ?? 'utilidad') as TipoDeHabilidad
      return [tipo, junta(TIPOS[tipo], detalle), 'Ver en Habilidades']
    }
    case 'termino':
      return ['pasiva', 'Término', 'Ver en el Glosario']
    case 'fit': {
      const peso = !!e.datos.peso && `cuesta ${e.datos.peso}`
      return ['laton', junta(detalle ? `Fit de ${detalle}` : 'Fit', peso), 'Ver fits']
    }
    case 'objeto':
      return ['laton', detalle ?? 'Objeto', 'Ver objeto']
    case 'clase': {
      if (!detalle) return ['laton', 'Clase', `Ver ${nombre}`]
      const nivel = detalle === '200' ? 'Godlike' : `nivel ${detalle}`
      return ['laton', junta(+detalle === 100 && 'Renacido', nivel), 'Ver evolución']
    }
    case 'raza':
      return ['laton', 'Raza', `Ver ${nombre}`]
    case 'regla':
      return ['laton', 'Regla', 'Ver la regla']
    case 'elemento':
      return ['laton', detalle ?? 'Elemento', 'Ver en Elementos']
    case 'mundo':
      return ['laton', detalle ?? 'Mundo', 'Ver en Mundo']
    case 'sesion':
      return ['laton', detalle ?? 'Sesión', 'Leer la sesión']

    case 'personaje':
      return ['laton', detalle ?? '', 'Ver su hoja']
  }
}
/** Los bonos de un objeto o de una evolución, en etiquetas */
function Bonos({ e }: { e: Entrada }) {
  const bonos = e.tipo === 'objeto' ? (e.datos as Datos) : e.datos.bonos
  const lista = listaDeBonos(bonos)
  if (!lista.length) return null
  return (
    <Fila g={8} style={{ flexWrap: 'wrap' }}>
      {lista.map(([b, n]) => (
        <Bono key={b} nombre={b} valor={typeof n === 'number' ? conSigno(n) : `${n}`} />
      ))}
    </Fila>
  )
}
export function VistaPrevia({ entrada: e }: { entrada: Entrada }) {
  const [color, debajo, enlace] = presenta(e)
  const { requisitos, porNivel } = e.datos
  const { HP = '[n.º]', SP = '[n.º]' } = porNivel ?? {}
  const pide = requisitos && enLista(requisitos)
  let texto: ReactNode = sinMarcas(e.resumen ?? '') || '[qué hace]'
  // De un estado, la primera frase: lo demás está en su página
  if (e.tipo === 'estado') texto = `${texto}`.split(/(?<=\.) (?=\p{Lu})/u)[0]
  if (e.tipo === 'clase' && e.detalle) texto = `Requisitos: ${pide ?? '[requisitos]'}.`
  if (e.tipo === 'objeto' && !e.resumen) texto = null
  return (
    <div className={e.datos.requisitos ? 'vista-previa ancha' : 'vista-previa'}>
      <Esquinas />
      <div className={`banda b-${color}`}>
        <b className="t-subtitulo">{e.nombre}</b>
        <span className="t-dato">{debajo}</span>
      </div>
      <div className="cuerpo">
        {texto && <p>{texto}</p>}
        <Bonos e={e} />
        {e.datos.formula && (
          <Fila g={8}>
            <Badge>{e.datos.formula}</Badge>
          </Fila>
        )}
        {e.tipo === 'clase' && porNivel && (
          <p className="t-dato suave">
            <b>+{HP} HP</b> y <b>+{SP} SP</b> por nivel
          </p>
        )}
        <EnlaceRosa to={rutaDe(e)}>{enlace}</EnlaceRosa>
      </div>
    </div>
  )
}
