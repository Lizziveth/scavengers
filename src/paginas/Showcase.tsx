import { useState, type ReactNode } from 'react'
import { Barra } from '../piezas/Barra.tsx'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { CampoTexto } from '../piezas/Campo.tsx'
import { Accion, Vuelta } from '../piezas/Enlace.tsx'
import { Badge, Bono, Chip } from '../piezas/Etiqueta.tsx'
import { Icono } from '../piezas/Icono.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { Gema, Rombo } from '../piezas/Rombo.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { ShowcaseDeEstados } from './ShowcaseDeEstados.tsx'
function Grupo({ nombre, children }: { nombre: string; children: ReactNode }) {
  return (
    <Columna g={16} alinea="flex-start">
      <h2 className="t-subtitulo">{nombre}</h2>
      {children}
    </Columna>
  )
}
export default function Showcase() {
  const [encendido, setEncendido] = useState(true)
  return (
    <>
      <Columna g={40} className="margen" style={{ paddingBlock: 56 }}>
        <h1 className="t-titulo">Showcase</h1>
        <Grupo nombre="Signos">
          <Fila g={24}>
            <Rombo />
            <Rombo lado={28} color="var(--fondo-liso)" borde="var(--laton)" />
            <Gema tipo="dano" />
            <Gema tipo="cura" />
            <Icono nombre="lupa" />
            <Icono nombre="abajo" />
            <Icono nombre="volver" color="var(--runa)" />
            <Icono nombre="cerrar" color="var(--texto-suave)" />
            <Icono nombre="latido" color="var(--runa)" />
          </Fila>
        </Grupo>
        <Grupo nombre="Botones">
          <Fila g={16}>
            <Boton tipo="primario">Abrir hoja</Boton>
            <Boton>Abrir hoja</Boton>
            <Boton disabled>Abrir hoja</Boton>
            <Boton tipo="primario" cargando="Guardando…" />
            <Boton bajo>Acceso</Boton>
            <Accion>+ Añadir</Accion>
            <Vuelta a="/showcase">Clases</Vuelta>
            <Interruptor nombre="Prueba" encendido={encendido} cambia={setEncendido} />
          </Fila>
        </Grupo>
        <Grupo nombre="Etiquetas">
          <Fila g={16}>
            <Badge>Archer</Badge>
            <Badge tono="laton">Nivel 49</Badge>
            <Badge tono="acento">Más reciente</Badge>
            <Chip tipo="dano" />
            <Chip tipo="buff" />
            <Bono nombre="DEX" valor="+70" />
            <Bono nombre="HP" valor="+500" />
          </Fila>
        </Grupo>
        <Grupo nombre="Campos">
          <Fila g={16} alinea="flex-start">
            <CampoTexto etiqueta="Nombre" placeholder="Nombre del personaje" />
            <CampoTexto etiqueta="Nombre" error="Escribe un nombre" />
            <Selector etiqueta="Clase" opciones={['Archer', 'Hunter', 'Mago']} />
          </Fila>
        </Grupo>
        <Grupo nombre="Barras">
          <div style={{ display: 'grid', gap: 24, width: 416 }}>
            <Barra tamano="grande" tipo="vida" nombre="Vida" ahora={5239} max={7660} />
            <Barra tamano="fina" tipo="sp" nombre="SP" ahora={2140} max={3913} />
            <Barra tamano="mini" tipo="sp" nombre="SP" ahora={2140} max={3913} />
          </div>
        </Grupo>
      </Columna>
      <ShowcaseDeEstados />
    </>
  )
}
