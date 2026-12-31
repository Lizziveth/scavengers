import type { Nivel } from '../../lib/mecanicas/tipos.ts'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoTexto } from '../../piezas/Campo.tsx'
import { Accion } from '../../piezas/Enlace.tsx'
type Props = {
  niveles: Nivel[]
  cambia: (niveles: Nivel[]) => void
  /** Las reglas tienen nombre y requisitos. Los estados, solo su número */
  regla: boolean
}
/** Los niveles de un estado, o los pasos de una regla */
export function Niveles({ niveles, cambia, regla }: Props) {
  const pon = (cual: number, campo: keyof Nivel, valor: string) =>
    cambia(
      niveles.map((n, i) => {
        if (i !== cual) return n
        const { [campo]: _antes, ...resto } = n
        if (!valor.trim()) return resto
        const lista = valor.split(',').map((x) => x.trim())
        return { ...resto, [campo]: campo === 'pide' ? lista : valor }
      }),
    )
  return (
    <Columna g={16}>
      {niveles.map((n, i) => (
        <Columna key={i} g={8} className="hundida">
          <Fila reparte="space-between">
            <span className="t-boton">
              {regla ? `Paso ${i + 1}` : `Nivel ${i + 1}`}
            </span>
            <Accion
              aria-label={`Quitar ${regla ? 'el paso' : 'el nivel'} ${i + 1}`}
              onClick={() => cambia(niveles.filter((_, m) => m !== i))}
            >
              Quitar
            </Accion>
          </Fila>
          <Fila g={8} alinea="flex-start">
            {regla && (
              <Columna llena>
                <CampoTexto
                  etiqueta="Nombre"
                  value={n.nombre ?? ''}
                  onChange={(e) => pon(i, 'nombre', e.target.value)}
                />
              </Columna>
            )}
            <div style={{ width: 112 }}>
              <CampoTexto
                etiqueta="Valor"
                value={n.valor ?? ''}
                placeholder="×1"
                onChange={(e) => pon(i, 'valor', e.target.value)}
              />
            </div>
            {!regla && (
              <Columna llena>
                <CampoTexto
                  etiqueta="Qué hace"
                  value={n.texto ?? ''}
                  onChange={(e) => pon(i, 'texto', e.target.value)}
                />
              </Columna>
            )}
          </Fila>
          {regla && (
            <>
              <CampoTexto
                etiqueta="Qué dice"
                value={n.texto ?? ''}
                onChange={(e) => pon(i, 'texto', e.target.value)}
              />
              <CampoTexto
                etiqueta="Qué pide, separado por comas"
                defaultValue={n.pide?.join(', ')}
                onBlur={(e) => pon(i, 'pide', e.target.value)}
              />
            </>
          )}
        </Columna>
      ))}
      <Accion
        style={{ alignSelf: 'flex-start' }}
        onClick={() => cambia([...niveles, {}])}
      >
        {regla ? '+ Añadir paso' : '+ Añadir nivel'}
      </Accion>
    </Columna>
  )
}
