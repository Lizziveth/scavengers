import { paraSubir } from '../lib/hoja/niveles.ts'
import { numero, porcentaje } from '../lib/numeros.ts'
import { Pista } from '../piezas/Barra.tsx'
import { Fila } from '../piezas/Caja.tsx'
type Props = { nivel: number; xp: number; tamano: 'grande' | 'fina'; vacia?: boolean }
export function Experiencia({ nivel, xp, tamano, vacia }: Props) {
  const hace = paraSubir(nivel)
  const parte = `${Math.floor(porcentaje(xp, hace))} %`
  const grande = tamano === 'grande'
  const falta = vacia ? 'Experiencia hacia' : `Faltan ${numero(hace - xp)} para`
  return (
    <div style={{ display: 'grid', gap: 8, minWidth: 0, flex: grande ? 1 : undefined }}>
      <Fila g={8} reparte="space-between" alinea={grande ? 'baseline' : 'center'}>
        {grande ? (
          <span className="suave">
            {falta} el nivel {nivel + 1}
          </span>
        ) : (
          <b className="t-dato-fuerte">Experiencia</b>
        )}
        <b className={grande ? 't-boton' : 't-dato-fuerte'}>{parte}</b>
      </Fila>
      <Pista tipo="xp" nombre="Experiencia" ahora={xp} max={hace} alta={grande} />
    </div>
  )
}
