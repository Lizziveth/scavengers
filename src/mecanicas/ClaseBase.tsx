import type { CSSProperties } from 'react'
import { useSearchParams } from 'react-router'
import { haceArbol, type Arbol as Datos, type Rama } from '../lib/mecanicas/arbol.ts'
import { usePonImagen } from '../lib/mecanicas/ponImagen.ts'
import type { OrigenEntero } from '../lib/mecanicas/tipos.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { EnlaceRosa, Vuelta } from '../piezas/Enlace.tsx'
import { Vacio } from '../piezas/EstadoDeLista.tsx'
import { Badge, Bono } from '../piezas/Etiqueta.tsx'
import { Prosa } from '../piezas/Prosa.tsx'
import { Arbol, ColumnaGodlike } from './Arbol.tsx'
import { Cabecera } from './Cabecera.tsx'
import './ClaseBase.css'
import { DeSuClase } from './DeSuClase.tsx'
import { Imagen } from './Imagen.tsx'
import { Tira } from './Tira.tsx'
type Props = {
  clase: OrigenEntero
  ramas: Rama[]
  piden: Record<string, string[]>
}
export function ClaseBase({ clase: c, ramas, piden }: Props) {
  const ponImagen = usePonImagen('origenes')
  const arbol = haceArbol(c, ramas)
  // Un solo camino, o ninguno todavía: la tira
  const enTira = c.expandida && arbol.filas < 2
  const largo = Math.max(...c.nombre.split(/\s/).map((palabra) => palabra.length))
  const { HP = '[n.º]', SP = '[n.º]' } = c.ficha.porNivel ?? {}
  return (
    <>
      <title>{`${c.nombre}, Scavengers`}</title>
      <Cabecera alto={c.expandida ? 472 : 520} arriba={24}>
        <Vuelta a="/mecanicas/clases" edita={`origenes-${c.id}`}>
          Clases
        </Vuelta>
        <div
          className={`quien-es ${c.expandida ? 'propia' : ''} ${arbol.godlike ? 'bajo-cima' : ''}`}
          style={{ '--largo': largo } as CSSProperties}
        >
          <Imagen
            imagen={c.imagen}
            estilo={{ width: 192, height: 240 }}
            sube={ponImagen?.(c.id)}
          />
          <Columna g={16} alinea="flex-start">
            <Fila g={16} style={{ flexWrap: 'wrap' }}>
              <h1 className="t-nombre">{c.nombre}</h1>
              {c.expandida && <Badge tono="laton">Expandida</Badge>}
            </Fila>
            {c.expandida && (
              <p className="t-lore suave">
                Creada por {c.ficha.creador ?? '[jugador]'}
              </p>
            )}
            {!c.expandida && c.nombre_en && (
              <p className="t-lore suave">{c.nombre_en}</p>
            )}
            <Prosa>{c.descripcion || '[descripción de la clase]'}</Prosa>
            <Fila g={8}>
              <Bono nombre="HP" valor={`+${HP} por nivel`} />
              <Bono nombre="SP" valor={`+${SP} por nivel`} />
            </Fila>
          </Columna>
        </div>
      </Cabecera>
      {enTira ? (
        <Tira clase={c} arbol={arbol} />
      ) : (
        <Evoluciones clase={c} arbol={arbol} piden={piden} />
      )}
      <div className="margen" style={{ paddingTop: enTira ? 72 : 96 }}>
        <DeSuClase key={c.id} id={c.id} nombre={c.nombre} enDos={!enTira} />
      </div>
    </>
  )
}
type PropsEvoluciones = Omit<Props, 'ramas'> & { arbol: Datos }
function Evoluciones({ clase, arbol, piden }: PropsEvoluciones) {
  const [notas] = useSearchParams()
  const slug = notas.get('elegida')
  const elegida = arbol.nodos.find((n) => n.rama.slug === slug)?.rama
  return (
    <section className="margen" style={{ paddingTop: 40 }}>
      <div className={arbol.godlike ? 'evoluciones con-cima' : 'evoluciones'}>
        <Fila g={24} style={{ flexWrap: 'wrap', rowGap: 8 }}>
          <h2 className="t-titulo-medio">Árbol de evoluciones</h2>
          {elegida && (
            <>
              <p className="suave">
                Elegida: <b className="nombre-fuerte">{elegida.nombre}</b>, con su
                camino encendido
              </p>
              <EnlaceRosa to={`/mecanicas/clases/${elegida.slug}`}>
                Ver evolución
              </EnlaceRosa>
            </>
          )}
          {!elegida && arbol.filas > 0 && (
            <p className="suave">Pulsa una para encender su camino</p>
          )}
        </Fila>
        {arbol.filas > 0 ? (
          <Arbol
            arbol={arbol}
            elegida={elegida}
            piden={piden}
            suyos={clase.expandida}
          />
        ) : (
          <Vacio>Todavía no se ha escrito el árbol de {clase.nombre}.</Vacio>
        )}
        {arbol.godlike && <ColumnaGodlike rama={arbol.godlike} ramas={arbol.ramas} />}
      </div>
    </section>
  )
}
