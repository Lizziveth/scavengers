import { useEdicion } from '../lib/ancho.ts'
import { nombreDeElemento } from '../lib/elementos.ts'
import { elementosDe } from '../lib/hoja/elementos.ts'
import { useGuardarHoja } from '../lib/hoja/guardar.ts'
import { maximo } from '../lib/hoja/stats.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Barra } from '../piezas/Barra.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Elemento } from '../piezas/Elemento.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { SubeImagen } from '../piezas/SubeImagen.tsx'
import { Experiencia } from './Experiencia.tsx'
import { Retrato } from './Retrato.tsx'
/** fondo: hasta dónde baja el escenario, desde las pestañas. null: ya lo hay */
export function CabeceraCompacta({
  hoja,
  fondo = 424,
}: {
  hoja: Hoja
  fondo?: number | null
}) {
  const { vida, sp, xp = 0 } = hoja.recursos
  const suyas = hoja.origenes.filter((o) => o.origen.tipo !== 'poder')
  const clases = suyas.map((o) => o.origen.nombre).join(', ') || '[clase], [raza]'
  const elementos = elementosDe(hoja)
  const puede = useEdicion(hoja.dueno)
  const guardar = useGuardarHoja(hoja)
  return (
    <header className="cabecera-compacta">
      {fondo !== null && (
        <div
          className="fondo-escenario f-escenario"
          style={{ height: `calc(${fondo + 64}px + var(--alto-menu))` }}
        />
      )}
      <Fila g={24} llena className="quien">
        {puede && !hoja.imagen ? (
          <SubeImagen
            texto="Subir"
            alSubir={(imagen) => guardar({ imagen })}
            estilo={{ width: 72, height: 96 }}
          />
        ) : (
          <Retrato imagen={hoja.imagen} nombre="" ancho={72} alto={96} vacio=" " />
        )}
        <Columna style={{ minWidth: 0 }}>
          <h1 className="t-titulo-medio">{hoja.nombre}</h1>
          <p className="suave">
            {clases}, nivel {hoja.nivel}
          </p>
          {elementos.length > 0 && (
            <Fila style={{ flexWrap: 'wrap', paddingTop: 4 }}>
              {elementos.map((e) => (
                <Elemento key={e} clave={e} lado={24} alt={nombreDeElemento(e)} />
              ))}
            </Fila>
          )}
        </Columna>
      </Fila>
      <div className="medida" style={{ width: 248 }}>
        <Barra
          tamano="fina"
          tipo="vida"
          nombre="Vida"
          ahora={vida?.ahora ?? 0}
          max={maximo(hoja, 'vida')}
        />
      </div>
      <div className="medida" style={{ width: 184 }}>
        <Barra
          tamano="fina"
          tipo="sp"
          nombre={sp?.nombre ?? 'SP'}
          ahora={sp?.ahora ?? 0}
          max={maximo(hoja, 'sp')}
        />
      </div>
      <div className="medida" style={{ width: 152 }}>
        <Experiencia tamano="fina" nivel={hoja.nivel} xp={xp} />
      </div>
      {puede && (
        <EnlaceBoton to={`/personajes/${hoja.slug}?editar`}>Editar hoja</EnlaceBoton>
      )}
    </header>
  )
}
