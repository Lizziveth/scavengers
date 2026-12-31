import { useState, type ComponentProps } from 'react'
import { leerNumero, numero } from '../lib/numeros.ts'
import { Campo } from './Campo.tsx'
type Props = Omit<ComponentProps<'input'>, 'value' | 'onChange'> & {
  valor: number
  cambia?: (n: number) => void
  /** Lo que se enseña en lugar del cero */
  cero?: string
  /** Los que se ven sin entrar. Dentro salen todos */
  decimales?: number
  /** Un símbolo delante: $ */
  simbolo?: string
}
export function Numero(props: Props) {
  const {
    valor,
    cambia,
    cero,
    decimales = 2,
    simbolo = '',
    className = '',
    ...p
  } = props
  /** Lo que se está escribiendo. null: nadie está dentro */
  const [texto, setTexto] = useState<string | null>(null)
  const quieto = cero && !valor ? cero : simbolo + numero(valor, decimales)

  return (
    <input
      type="text"
      inputMode="decimal"
      autoComplete="off"
      {...p}
      className={`hueco ${className}`}
      readOnly={!cambia}
      aria-invalid={p['aria-invalid'] || (texto !== null && leerNumero(texto) === null)}
      value={texto ?? quieto}
      onFocus={(e) => {
        if (!cambia) return
        setTexto(valor ? String(valor).replace('.', ',') : '')
        const campo = e.currentTarget
        requestAnimationFrame(() => campo.select())
      }}
      onChange={(e) => {
        setTexto(e.target.value)
        const n = leerNumero(e.target.value)
        if (n !== null) cambia?.(n)
      }}
      onBlur={(e) => {
        setTexto(null)
        p.onBlur?.(e)
      }}
    />
  )
}
export function CampoNumero({
  etiqueta,
  error,
  ...p
}: Props & { etiqueta: string; error?: string }) {
  return (
    <Campo etiqueta={etiqueta} error={error}>
      {(union) => <Numero {...p} {...union} />}
    </Campo>
  )
}
