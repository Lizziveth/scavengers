import { parrafos } from '../lib/texto.ts'
import { Texto } from './Texto.tsx'
import './Prosa.css'
type Props = {
  /** Un texto con líneas vacías, o los párrafos ya sueltos */
  children: string | string[]
  /** La letra de los relatos, y la inicial grande del primer párrafo */
  relato?: boolean
  capital?: boolean
}
export function Prosa({ children, relato, capital }: Props) {
  const lista = typeof children === 'string' ? parrafos(children) : children
  return (
    <div className={`prosa ${relato ? 'relato' : ''} ${capital ? 'con-capital' : ''}`}>
      {lista.map((p, i) => (
        <p key={i}>
          <Texto>{p}</Texto>
        </p>
      ))}
    </div>
  )
}
