import { CON_DIBUJO, nombreDeElemento } from '../lib/elementos.ts'
import './Elemento.css'
type Props = {
  clave: string
  lado: number
  /** Cuando el nombre no está escrito al lado */
  alt?: string
}
export function Elemento({ clave, lado, alt = '' }: Props) {
  const dibujo = CON_DIBUJO.has(clave) ? clave : 'otro'
  return (
    <img
      className="elemento"
      src={`/elementos/${dibujo}.webp`}
      alt={alt}
      title={alt || undefined}
      width={lado}
      height={lado}
      loading="lazy"
    />
  )
}
type PropsElige = {
  titulo: string
  lista: string[]
  elegidos: string[]
  cambia: (elegidos: string[]) => void
  /** El inicial de un elementalista: uno y obligatorio */
  soloUno?: boolean
}
/** Las piezas, para encenderlas y apagarlas */
export function EligeElementos(p: PropsElige) {
  const { titulo, lista, elegidos, cambia, soloUno } = p
  const pulsa = (clave: string) => {
    if (soloUno) return cambia([clave])
    const esta = elegidos.includes(clave)
    cambia(esta ? elegidos.filter((e) => e !== clave) : [...elegidos, clave])
  }
  return (
    <fieldset className="elige-elementos">
      <legend>{titulo}</legend>
      {lista.map((clave) => (
        <label key={clave}>
          <input
            type={soloUno ? 'radio' : 'checkbox'}
            name={soloUno ? 'elemento' : undefined}
            required={soloUno}
            checked={elegidos.includes(clave)}
            onChange={() => pulsa(clave)}
          />
          <Elemento clave={clave} lado={56} />
          {nombreDeElemento(clave)}
        </label>
      ))}
    </fieldset>
  )
}
