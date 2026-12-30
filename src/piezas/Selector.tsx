import type { ComponentProps } from 'react'
import { Campo } from './Campo.tsx'
/**opcion puede ser un texto o una pareja de valor y texto */
export type Opcion = string | readonly [valor: string, texto: string]
type Props = ComponentProps<'select'> & {
  etiqueta: string
  error?: string
  opciones: readonly Opcion[]
  /**lo que se vecuando todavía no hay nada elegido */
  vacio?: string
}
export function Selector({ etiqueta, error, opciones, vacio, ...p }: Props) {
  return (
    <Campo etiqueta={etiqueta} error={error}>
      {(union) => (
        <select className="hueco" {...p} {...union}>
          {vacio && <option value="">{vacio}</option>}
          {opciones.map((o) => {
            const [valor, texto] = typeof o === 'string' ? [o, o] : o
            return (
              <option key={valor} value={valor}>
                {texto}
              </option>
            )
          })}
        </select>
      )}
    </Campo>
  )
}
