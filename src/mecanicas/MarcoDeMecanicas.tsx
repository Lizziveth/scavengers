import { Outlet } from 'react-router'
import { Pestanas } from '../marco/Pestanas.tsx'
const PESTANAS = [
  ['/mecanicas/reglas', 'Reglas'],
  ['/mecanicas/clases', 'Clases'],
  ['/mecanicas/razas', 'Razas'],
  ['/mecanicas/elementos', 'Elementos'],
  ['/mecanicas/estados', 'Estados alterados'],
  ['/mecanicas/habilidades', 'Habilidades'],
  ['/mecanicas/fits', 'Fits'],
  ['/mecanicas/objetos', 'Objetos'],
  ['/mecanicas/glosario', 'Glosario'],
] as const
export function MarcoDeMecanicas() {
  return (
    <>
      <Pestanas nombre="Secciones de Mecánicas" pestanas={PESTANAS} exactas={false} />
      <Outlet />
    </>
  )
}
