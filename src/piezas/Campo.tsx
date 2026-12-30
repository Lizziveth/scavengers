import { useId, type ComponentProps, type ReactNode } from 'react'
import './Campo.css'
type Extra = { etiqueta: string; error?: string }
/** el campo pues*/
export function Campo({
  etiqueta,
  error,
  children,
}: Extra & { children: (p: object) => ReactNode }) {
  const id = useId()
  const nota = error ? `${id}-error` : undefined
  return (
    <div className="campo">
      <label htmlFor={id}>{etiqueta}</label>
      {children({ id, 'aria-invalid': !!error, 'aria-describedby': nota })}
      {error && (
        <p id={nota} className="error" role="alert">
          {error}
        </p>
      )}
    </div>
  )
}
export function CampoTexto({ etiqueta, error, ...p }: Extra & ComponentProps<'input'>) {
  return (
    <Campo etiqueta={etiqueta} error={error}>
      {(union) => <input type="text" className="hueco" {...p} {...union} />}
    </Campo>
  )
}
export function CampoLargo({
  etiqueta,
  error,
  ...p
}: Extra & ComponentProps<'textarea'>) {
  return (
    <Campo etiqueta={etiqueta} error={error}>
      {(union) => <textarea className="hueco" {...p} {...union} />}
    </Campo>
  )
}
