import { CORTOS, LARGOS } from '../lib/hoja/identidad.ts'
import { Columna } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { DatoEditable, DatoFecha } from '../piezas/DatoEditable.tsx'
const lista = (texto: string) => texto.split(', ')
const ALINEAMIENTOS =
  'Lawful Good, Neutral Good, Chaotic Good, Lawful Neutral, True Neutral, ' +
  'Chaotic Neutral, Lawful Evil, Neutral Evil, Chaotic Evil'
const SIGNOS =
  'Aries, Tauro, Géminis, Cáncer, Leo, Virgo, Libra, Escorpio, Sagitario, ' +
  'Capricornio, Acuario, Piscis'
const OPCIONES: Record<string, string[]> = {
  sexo: lista('F, M'),
  signo: lista(SIGNOS),
  alineamiento: lista(ALINEAMIENTOS),
  rol: lista('Tanque, Atacante'),
}
type Datos = Record<string, string>
type Props = { identidad: Datos; cambia: (identidad: Datos) => void }
export function IdentidadEditable({ identidad, cambia }: Props) {
  const p = (clave: string, nombre: string) => ({
    nombre,
    valor: identidad[clave] ?? '',
    cambia: (valor: string) => cambia({ ...identidad, [clave]: valor }),
  })
  return (
    <Columna g={16}>
      <h2 className="t-subtitulo">Identidad</h2>
      <Columna g={8}>
        {CORTOS.map(([clave, nombre]) =>
          clave === 'nacimiento' ? (
            <DatoFecha key={clave} {...p(clave, nombre)} />
          ) : (
            <DatoEditable
              key={clave}
              {...p(clave, nombre)}
              opciones={OPCIONES[clave]}
            />
          ),
        )}
      </Columna>
      <Columna g={16} style={{ paddingTop: 8 }}>
        {LARGOS.map(([clave, nombre]) => (
          <CampoTexto
            key={clave}
            etiqueta={nombre}
            value={identidad[clave] ?? ''}
            placeholder={
              clave === 'soundtrack'
                ? 'Un nombre o un enlace de YouTube'
                : `[${nombre.toLowerCase()}]`
            }
            onChange={(e) => cambia({ ...identidad, [clave]: e.target.value })}
          />
        ))}
      </Columna>
    </Columna>
  )
}
