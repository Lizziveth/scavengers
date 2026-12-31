import { useState } from 'react'
import { usePendientes, type Pendiente } from '../lib/mecanicas/formulas.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
import { Chip } from '../piezas/Etiqueta.tsx'
import { Selector } from '../piezas/Selector.tsx'
import { EditarFormula } from './EditarFormula.tsx'
import './FilaDeMecanica.css'
export function FormulasPendientes() {
  const { data, error, mutate } = usePendientes()
  const [origen, setOrigen] = useState('')
  const [abierta, setAbierta] = useState<Pendiente | null>(null)
  const lista = data ?? []
  const vistas = lista.filter((h) => !origen || h.origen.nombre === origen)
  return (
    <Columna g={16}>
      <Fila g={24} reparte="space-between" alinea="flex-end">
        <Fila g={16} alinea="baseline">
          <h2 className="t-titulo-medio">Fórmulas pendientes</h2>
          {data && <span className="suave">{vistas.length}</span>}
        </Fila>
        <div style={{ width: 224 }}>
          <Selector
            etiqueta="Clase, raza o poder"
            vacio="Todas"
            opciones={[...new Set(lista.map((h) => h.origen.nombre))]}
            value={origen}
            onChange={(e) => setOrigen(e.target.value)}
          />
        </div>
      </Fila>
      {error && <NoCarga que="las fórmulas" reintenta={() => mutate()} />}
      {!data && !error && <Cargando filas={8} />}
      {data && !vistas.length && (
        <Vacio>Todas las habilidades tienen su fórmula.</Vacio>
      )}
      <div>
        {vistas.map((h) => (
          <div key={h.id} className="fila-mecanica">
            <span className="nombre t-boton">{h.nombre}</span>
            <span className="de suave">{h.origen.nombre}</span>
            <span className="tipo">
              <Chip tipo={h.tipo} />
            </span>
            <span className="cambio suave">{h.efecto}</span>
            <Accion
              aria-label={`Escribir la fórmula de ${h.nombre}`}
              onClick={() => setAbierta(h)}
            >
              Escribir
            </Accion>
          </div>
        ))}
      </div>
      {abierta && (
        <EditarFormula key={abierta.id} h={abierta} cierra={() => setAbierta(null)} />
      )}
    </Columna>
  )
}
