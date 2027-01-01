import { Outlet } from 'react-router'
import { Pestanas } from '../marco/Pestanas.tsx'
const PESTANAS = [
  ['/historia', 'Resumen'],
  ['/historia/tiempo', 'Línea de tiempo'],
  ['/historia/sesiones', 'Sesiones'],
  ['/historia/mundo', 'Mundo'],
] as const
export function MarcoDeHistoria() {
  return (
    <>
      <Pestanas nombre="Secciones de Historia" pestanas={PESTANAS} />
      <Outlet />
    </>
  )
}
