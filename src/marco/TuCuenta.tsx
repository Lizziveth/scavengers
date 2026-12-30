import { salir } from '../lib/cuenta.ts'
import type { Perfil } from '../lib/tipos.ts'
import { Boton } from '../piezas/Boton.tsx'
import { Fila } from '../piezas/Caja.tsx'
import { EnlaceBoton } from '../piezas/Enlace.tsx'
import { Badge } from '../piezas/Etiqueta.tsx'
import { PieDeVentana, Ventana } from '../piezas/Ventana.tsx'
function permiso({ activo, rol }: Perfil) {
  if (!activo) return 'Tu cuenta espera a que el GM la active. Puedes verlo todo.'
  if (rol === 'gm') return 'Puedes editar todas las hojas, las mecánicas y la historia.'
  return 'Puedes crear personajes y editar tus hojas.'
}
export function TuCuenta({ perfil, cierra }: { perfil: Perfil; cierra: () => void }) {
  const esGM = perfil.activo && perfil.rol === 'gm'
  return (
    <Ventana titulo="Tu cuenta" cierra={cierra} ancho={416} className="acceso">
      <Fila g={16}>
        <b className="t-boton">{perfil.nombre}</b>
        <Badge tono={esGM ? 'laton' : 'neutro'}>{esGM ? 'GM' : 'Jugador'}</Badge>
      </Fila>
      <p className="suave">{permiso(perfil)}</p>
      <PieDeVentana>
        <Boton
          onClick={async () => {
            await salir()
            cierra()
          }}
        >
          Cerrar sesión
        </Boton>
        {esGM && (
          <EnlaceBoton tipo="primario" to="/panel/cronica" onClick={cierra}>
            Panel GM
          </EnlaceBoton>
        )}
      </PieDeVentana>
    </Ventana>
  )
}
