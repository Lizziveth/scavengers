import './Contador.css'
type Props = {
  /** Qué cuenta. Lo oye quien usa un lector de pantalla */
  nombre: string
  valor: number
  cambia?: (n: number) => void
  min?: number
  max?: number
}
export function Contador({ nombre, valor, cambia, min = 0, max = 999 }: Props) {
  const boton = (texto: string, dice: string, n: number) => (
    <button
      type="button"
      className="t-simbolo"
      aria-label={`${dice}, ${nombre}`}
      disabled={!cambia || n < min || n > max}
      onClick={() => cambia?.(n)}
    >
      {texto}
    </button>
  )
  return (
    <div className="contador" role="group" aria-label={nombre}>
      {boton('−', 'Menos', valor - 1)}
      <output className="t-boton">{valor}</output>
      {boton('+', 'Más', valor + 1)}
    </div>
  )
}
