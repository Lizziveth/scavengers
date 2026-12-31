import { Outlet } from 'react-router'
import { Pestanas } from '../marco/Pestanas.tsx'
import { SoloGM } from '../marco/SoloGM.tsx'
const PESTANAS = [
  ['/panel', 'Crónica'],
  ['/panel/personajes', 'Personajes'],
  ['/panel/mecanicas', 'Mecánicas'],
  ['/panel/formulas', 'Fórmulas pendientes'],
] as const
export function MarcoDePanel() {
  return (
    <SoloGM>
      <Pestanas nombre="Secciones del panel" pestanas={PESTANAS} />
      <Outlet />
    </SoloGM>
  )
}
