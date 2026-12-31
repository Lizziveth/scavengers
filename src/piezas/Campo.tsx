import { useEffect, useId, type ComponentProps, type ReactNode } from 'react'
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
  const falla = !!error
  // Al pulsar Guardar, el foco salta al primer campo que falla
  useEffect(() => {
    if (falla && document.activeElement?.tagName === 'BUTTON') {
      document.getElementById(id)?.focus()
    }
  }, [falla, id])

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
      {(union) => (
        <input type="text" className="hueco" autoComplete="off" {...p} {...union} />
      )}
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
