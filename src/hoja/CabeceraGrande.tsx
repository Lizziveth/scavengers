import { useGuardarHoja } from '../lib/hoja/guardar.ts'
import { maximo } from '../lib/hoja/stats.ts'
import type { Hoja } from '../lib/hoja/tipos.ts'
import { Barra } from '../piezas/Barra.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { SubeImagen } from '../piezas/SubeImagen.tsx'
import { Experiencia } from './Experiencia.tsx'
import { Retrato } from './Retrato.tsx'
export function Barras({ hoja }: { hoja: Hoja }) {
  const { vida, sp, xp = 0 } = hoja.recursos
  const nombre = sp?.nombre ?? 'SP'
  return (
    <Columna g={24}>
      <Barra
        tamano="grande"
        destaca
        tipo="vida"
        nombre="Vida"
        ahora={vida?.ahora ?? 0}
        max={maximo(hoja, 'vida')}
      />
      <Fila g={24} alinea="flex-end">
        <div style={{ width: 416 }}>
          <Barra
            tamano="grande"
            tipo="sp"
            nombre={nombre}
            ahora={sp?.ahora ?? 0}
            max={maximo(hoja, 'sp')}
          />
        </div>
        <Experiencia
          tamano="grande"
          nivel={hoja.nivel}
          xp={xp}
          vacia={!Object.keys(hoja.stats).length}
        />
      </Fila>
    </Columna>
  )
}
/** Avatar 114, Xelor 111… Si no tiene ninguna, [clase] y [raza] */
export function Insignias({ hoja }: { hoja: Hoja }) {
  const suyos = hoja.origenes.filter((o) => o.origen.tipo !== 'poder')
  if (!suyos.length) {
    return (
      <>
        <Badge>[clase]</Badge>
        <Badge>[raza]</Badge>
      </>
    )
  }
  return suyos.map(({ nivel, origen }) => (
    <Badge key={origen.id}>
      {origen.nombre} {nivel}
    </Badge>
  ))
}
/** La etiqueta del nivel. Para quien puede editar, abre Subir de nivel */
export function Nivel({ hoja, sube }: { hoja: Hoja; sube?: () => void }) {
  const vacia = !Object.keys(hoja.stats).length && hoja.nivel === 1
  const texto = `Nivel ${vacia && !sube ? '[n.º]' : hoja.nivel}`
  if (!sube) return <Badge tono="laton">{texto}</Badge>
  return (
    <button
      type="button"
      className="etiqueta laton pulsable"
      title="Subir de nivel"
      onClick={sube}
    >
      {texto}
    </button>
  )
}
export function CabeceraGrande({ hoja, sube }: { hoja: Hoja; sube?: () => void }) {
  const guardar = useGuardarHoja(hoja)
  return (
    <section className={`cabecera-grande margen ${hoja.imagen ? '' : 'corta'}`}>
      <div className="fondo-escenario f-escenario" />
      <div className="textos">
        <Columna g={8}>
          <h1 className="nombre-grande">{hoja.nombre}</h1>
          <p className={hoja.apodo ? 't-lore' : 't-lore suave'}>
            {hoja.apodo ?? '[apodo]'}
          </p>
        </Columna>
        <Fila g={8} style={{ minHeight: 48 }}>
          <Fila g={8} llena style={{ flexWrap: 'wrap' }}>
            <Insignias hoja={hoja} />
            <Nivel hoja={hoja} sube={sube} />
          </Fila>
          {sube && <EnlaceBoton to="?editar">Editar hoja</EnlaceBoton>}
        </Fila>
        <Barras hoja={hoja} />
      </div>
      <div className="en-arco">
        {sube && !hoja.imagen ? (
          <SubeImagen
            alSubir={(imagen) => guardar({ imagen })}
            estilo={{ width: 408, height: 544 }}
          />
        ) : (
          <Retrato
            imagen={hoja.imagen}
            nombre={hoja.nombre}
            ancho={408}
            alto={hoja.imagen ? 632 : 544}
          />
        )}
      </div>
    </section>
  )
}
