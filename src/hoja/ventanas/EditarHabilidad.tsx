import { useState } from 'react'
import { useAcciones } from '../../lib/hoja/acciones.ts'
import { comoSePide, conMayuscula, probar } from '../../lib/formulas/probar.ts'
import type { Familia, Habilidad } from '../../lib/hoja/habilidades.ts'
import type { Hoja } from '../../lib/hoja/tipos.ts'
import { TIPOS, type TipoDeHabilidad } from '../../lib/tipos.ts'
import { Boton } from '../../piezas/Boton.tsx'
import { Columna, Fila } from '../../piezas/Caja.tsx'
import { CampoLargo, CampoTexto } from '../../piezas/Campo.tsx'
import { Dato } from '../../piezas/Dato.tsx'
import { Accion, EnlaceRosa } from '../../piezas/Enlace.tsx'
import { Badge, Chip } from '../../piezas/Etiqueta.tsx'
import { Interruptor } from '../../piezas/Interruptor.tsx'
import { Selector } from '../../piezas/Selector.tsx'
import { PieDeVentana, Ventana } from '../../piezas/Ventana.tsx'
const LISTA_DE_TIPOS = Object.entries(TIPOS)
type Props = {
  hoja: Hoja
  familias: Familia[]
  /** Sin habilidad, es una nueva */
  habilidad?: Habilidad
  /** Dónde nace una nueva: lo que se estaba mirando */
  sitio?: { origen_id: number; grupo?: string }
  cierra: () => void
}
export function EditarHabilidad(p: Props) {
  const { hoja, familias, habilidad: h, sitio, cierra } = p
  const { guardaHabilidad, quitaHabilidad } = useAcciones(hoja)
  const [d, setD] = useState({
    tipo: h?.tipo ?? ('dano' as TipoDeHabilidad),
    nombre: h?.nombre ?? '',
    efecto: h?.efecto ?? '',
    origen_id: h ? h.origen_id : (sitio?.origen_id ?? null),
    grupo: h?.grupo ?? sitio?.grupo ?? '',
    formula: h?.formula ?? '',
    critico: h?.critico ?? false,
  })
  const [falta, setFalta] = useState(false)
  const [dato, setDato] = useState<string | null>(null)
  const cambia = (cambios: Partial<typeof d>) => setD({ ...d, ...cambios })
  const prueba = d.formula.trim() ? probar(d.formula) : null
  const familia = familias.find((f) => f.origen.id === d.origen_id)
  const base = h?.fila.base
  async function guarda() {
    const nombre = d.nombre.trim()
    const formula = d.formula.trim() || null
    if (!nombre || (prueba && !prueba.bien)) return setFalta(true)
    /** Lo que es igual que en Mecánicas se guarda vacío */
    const propio = <T,>(valor: T, original?: T) => (valor === original ? null : valor)
    const datos = {
      origen_id: d.origen_id,
      grupo: d.grupo.trim() || null,
      nombre: propio(nombre, base?.nombre),
      tipo: propio(d.tipo, base?.tipo),
      efecto: propio(d.efecto.trim(), base?.efecto),
      formula: propio(formula, base?.formula),
      critico: propio(d.critico, base?.critico),
    }
    if (await guardaHabilidad(h ?? null, datos, nombre)) cierra()
  }
  /** Vacío quiere decir "como en la wiki" */
  async function vuelve() {
    const vacio = { nombre: null, tipo: null, efecto: null, formula: null }
    const todo = { ...vacio, critico: null, etiquetas: null, datos: [] }
    if (h && (await guardaHabilidad(h, todo, base?.nombre ?? ''))) cierra()
  }
  function anadeDato() {
    const limpio = dato?.trim().replace(/\s+/g, '_')
    if (limpio) cambia({ formula: d.formula ? `${d.formula} + ${limpio}` : limpio })
    setDato(null)
  }
  return (
    <Ventana titulo={h ? h.nombre : 'Nueva habilidad'} cierra={cierra} ancho={600}>
      <Fila g={16} alinea="flex-start">
        <div style={{ width: 144 }}>
          <Selector
            etiqueta="Tipo"
            opciones={LISTA_DE_TIPOS}
            value={d.tipo}
            onChange={(e) => cambia({ tipo: e.target.value as TipoDeHabilidad })}
          />
        </div>
        <div style={{ flex: 1 }}>
          <CampoTexto
            etiqueta="Nombre"
            value={d.nombre}
            placeholder="Nombre de la habilidad"
            error={falta && !d.nombre.trim() ? 'Falta el nombre' : undefined}
            onChange={(e) => cambia({ nombre: e.target.value })}
          />
        </div>
      </Fila>
      <CampoLargo
        etiqueta="Efecto"
        value={d.efecto}
        placeholder="Qué hace la habilidad"
        style={{ height: 88, minHeight: 88 }}
        onChange={(e) => cambia({ efecto: e.target.value })}
      />
      <div className="mitades">
        <Selector
          etiqueta="Clase o raza"
          vacio="Ninguna"
          opciones={familias.map((f) => [String(f.origen.id), f.rotulo] as const)}
          value={d.origen_id ?? ''}
          onChange={(e) => cambia({ origen_id: Number(e.target.value) || null })}
        />
        <CampoTexto
          etiqueta="Grupo, si quieres"
          list="grupos"
          value={d.grupo}
          onChange={(e) => cambia({ grupo: e.target.value })}
        />
        <datalist id="grupos">
          {familia?.grupos.map((g) => (
            <option key={g.nombre}>{g.nombre}</option>
          ))}
        </datalist>
      </div>
      <p className="t-dato suave">
        Escribe un grupo nuevo para crearlo. Sin grupo, la habilidad va suelta en su
        clase o raza.
      </p>
      <CampoTexto
        etiqueta="Fórmula"
        value={d.formula}
        placeholder="(SAB + 1D10) × enemigos"
        error={prueba && !prueba.bien ? prueba.error : undefined}
        onChange={(e) => cambia({ formula: e.target.value })}
      />
      <Columna g={8}>
        <Fila reparte="space-between">
          <span className="t-dato suave">Datos que pide al lanzarla</span>
          <Accion onClick={() => setDato('')}>+ Añadir dato</Accion>
        </Fila>
        {dato !== null && (
          <Fila g={8} alinea="flex-end">
            <div style={{ flex: 1 }}>
              <CampoTexto
                etiqueta="1D10, dados, enemigos, cargas…"
                value={dato}
                autoFocus
                onChange={(e) => setDato(e.target.value)}
                onKeyDown={(e) => e.key === 'Enter' && anadeDato()}
              />
            </div>
            <Boton onClick={anadeDato}>Sumar a la fórmula</Boton>
          </Fila>
        )}
        <Columna g={8} className="hundida">
          {prueba?.bien && prueba.pide.length > 0 ? (
            prueba.pide.map((x) => (
              <Dato key={x} nombre={conMayuscula(x)}>
                {comoSePide(x)}
              </Dato>
            ))
          ) : (
            <span className="suave">Nada: sale solo con tu hoja.</span>
          )}
        </Columna>
      </Columna>
      <Fila g={16}>
        <Interruptor
          nombre="Puede ser crítico"
          encendido={d.critico}
          cambia={(critico) => cambia({ critico })}
        />
        <Columna>
          <span className="t-boton">Puede ser crítico</span>
          <span className="t-dato suave">Se calcula solo, con tu daño crítico</span>
        </Columna>
      </Fila>
      <Columna g={8}>
        <span className="t-dato suave">Así quedará en la calculadora</span>
        <Fila g={16} className="hundida muestra">
          <Chip tipo={d.tipo} />
          <span className="t-boton" style={{ flex: 1 }}>
            {d.nombre || '[nombre]'}
          </span>
          {d.formula && <Badge>{d.formula}</Badge>}
          {d.critico && <Badge tono="laton">Crítico</Badge>}
        </Fila>
      </Columna>
      {base && h.cambiada && (
        <Fila g={16} style={{ flexWrap: 'wrap' }}>
          <span className="t-dato suave">Modificada en esta hoja.</span>
          <EnlaceRosa
            to={`/mecanicas/habilidades?q=${encodeURIComponent(base.nombre)}`}
          >
            Ver la original
          </EnlaceRosa>
          <Accion onClick={vuelve}>Volver a la original</Accion>
        </Fila>
      )}
      {!h && <p className="t-dato suave">Al guardarla sale también en la wiki.</p>}

      <PieDeVentana>
        {h && (
          <Boton onClick={async () => (await quitaHabilidad(h)) && cierra()}>
            {base ? 'Quitar de la hoja' : 'Borrar'}
          </Boton>
        )}
        {!h && <Boton onClick={cierra}>Cancelar</Boton>}
        <Boton tipo="primario" onClick={guarda}>
          {h ? 'Guardar habilidad' : 'Añadir habilidad'}
        </Boton>
      </PieDeVentana>
    </Ventana>
  )
}
