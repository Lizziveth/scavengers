import { useState } from 'react'
import { useCuentas, useGuardaCuenta, type Cuenta } from '../lib/cuentas.ts'
import type { EnLista } from '../lib/hoja/lista.ts'
import { useQuien } from '../lib/quien.ts'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Accion } from '../piezas/Enlace.tsx'
import { Cargando, NoCarga } from '../piezas/EstadoDeLista.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { Interruptor } from '../piezas/Interruptor.tsx'
import { EditarCuenta } from './EditarCuenta.tsx'
import './FilaDeMecanica.css'
export function CuentasDelGrupo({ personajes }: { personajes: EnLista[] }) {
  const { perfil } = useQuien()
  const { data, error, mutate } = useCuentas()
  const guarda = useGuardaCuenta()
  const [abierta, setAbierta] = useState<Cuenta | null>(null)
  return (
    <Columna g={16}>
      <Fila reparte="space-between" style={{ flexWrap: 'wrap', gap: '4px 16px' }}>
        <h2 className="t-titulo-medio">Cuentas del grupo</h2>
        <span className="t-dato suave">
          Con el interruptor encendido, puede editar sus hojas
        </span>
      </Fila>
      {error && <NoCarga que="las cuentas" reintenta={() => mutate()} />}
      {!data && !error && <Cargando filas={4} />}
      <div>
        {data?.map((c) => {
          const suyas = personajes.filter((p) => p.dueno === c.id)
          return (
            <div key={c.id} className="fila-mecanica">
              <span className="nombre t-boton">{c.nombre}</span>
              <span className="de">
                {c.rol === 'gm' && <Badge tono="laton">GM</Badge>}
                {c.rol === 'jugador' && <span className="suave">Jugador</span>}
                {!c.activo && <span className="suave">, espera tu permiso</span>}
              </span>
              <span className="cambio suave">
                {suyas.map((p) => p.nombre).join(', ') || 'No lleva ninguna hoja'}
              </span>
              <Interruptor
                nombre={`${c.nombre} puede editar`}
                encendido={c.activo}
                apagado={c.id === perfil?.id}
                cambia={(activo) => guarda(c, { activo })}
              />
              <Accion
                aria-label={`Editar la cuenta de ${c.nombre}`}
                onClick={() => setAbierta(c)}
              >
                Editar
              </Accion>
            </div>
          )
        })}
      </div>
      {abierta && (
        <EditarCuenta
          cuenta={abierta}
          personajes={personajes}
          tuya={abierta.id === perfil?.id}
          cierra={() => setAbierta(null)}
        />
      )}
    </Columna>
  )
}
