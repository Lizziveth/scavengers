import { Rombo } from './Rombo.tsx'
const TEXTO = 'Modificado en esta hoja'
/** El remache de lo que ya no es igual que en la wiki */
export function Modificada() {
  return (
    <span
      role="img"
      aria-label={TEXTO}
      title={TEXTO}
      style={{ flex: 'none', display: 'inline-block' }}
    >
      <Rombo lado={10} />
    </span>
  )
}
