import { useState } from 'react'
import { useAvisar } from '../lib/avisos.ts'
import { olvidaTipo, useTipos, type TipoNuevo } from '../lib/calculadora/nuevosTipos.ts'
import { DANOS, ETIQUETAS } from '../lib/calculadora/tipos.ts'
import { leeDe } from '../lib/campos.ts'
import { aSlug } from '../lib/slug.ts'
import { useWiki } from '../lib/wiki.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { Selector } from '../piezas/Selector.tsx'
const CLASES = [
  ['ataque', 'De ataque'],
  ['dano', 'De daño'],
] as const
/** Las categorías que el GM añade a las calculadoras */
export function TiposDelPanel() {
  const { guarda, borra } = useWiki('tipos')
  const { data: tipos = [] } = useTipos()
  const avisar = useAvisar()
  const [sobra, setSobra] = useState<TipoNuevo | null>(null)
  async function anade(campos: FormData) {
    const { texto } = leeDe(campos)
    const nombre = texto('nombre')
    const clave = aSlug(nombre).replaceAll('-', '_')
    if (clave in ETIQUETAS || clave in DANOS) {
      return avisar({ tipo: 'mal', texto: `${nombre} ya está en la lista` })
    }
    await guarda(null, { clase: texto('clase'), clave, nombre }, nombre)
  }
  return (
    <Columna g={16}>
      <h2 className="t-titulo-medio">Tipos de ataque y de daño</h2>
      <p className="suave">
        Los que añadas salen en las habilidades, los modificadores y las dos
        calculadoras. Por ejemplo: Con palillos, de ataque. Hielo, de daño.
      </p>
      <form action={anade}>
        <Fila g={16} alinea="flex-end" style={{ flexWrap: 'wrap' }}>
          <CampoTexto etiqueta="Nombre" name="nombre" required />
          <Selector etiqueta="Clase" name="clase" opciones={CLASES} />
          <Boton type="submit">Añadir tipo</Boton>
        </Fila>
      </form>
      <Fila g={16} style={{ flexWrap: 'wrap' }}>
        {tipos.map((t) => (
          <Fila key={t.id} g={8}>
            <Badge>
              {t.nombre}
              <span className="suave">{t.clase === 'dano' ? 'daño' : 'ataque'}</span>
            </Badge>
            <Accion aria-label={`Quitar ${t.nombre}`} onClick={() => setSobra(t)}>
              Quitar
            </Accion>
          </Fila>
        ))}
      </Fila>
      {sobra && (
        <Confirmar
          titulo={`Quitar ${sobra.nombre}`}
          texto="Los bonos que dependían de este tipo dejan de contar."
          boton="Quitar tipo"
          confirma={async () => {
            if (await borra(sobra.id, sobra.nombre)) olvidaTipo(sobra.clave)
          }}
          cierra={() => setSobra(null)}
        />
      )}
    </Columna>
  )
}
