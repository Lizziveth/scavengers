import { Silueta } from '../hoja/Puesto.tsx'
import { siluetaDe } from '../lib/mecanicas/objeto.ts'
import type { ObjetoDeWiki } from '../lib/mecanicas/tipos.ts'
import './HuecoDeObjeto.css'
/** El objeto en su hueco, o la silueta de su puesto si no tiene imagen */
export function HuecoDeObjeto({ objeto: o }: { objeto: ObjetoDeWiki }) {
  const clase = o.sobresale ? 'hueco-de-objeto sobresale' : 'hueco-de-objeto'
  return (
    <span className={`${clase} f-nicho`}>
      {o.imagen ? (
        <img src={o.imagen} alt="" loading="lazy" />
      ) : (
        <Silueta puesto={siluetaDe(o.puesto)} />
      )}
    </span>
  )
}
