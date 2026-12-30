import { Icono } from '../piezas/Icono.tsx'
export function Pie() {
  return (
    <footer className="pie margen">
      <i />
      <Icono nombre="latido" color="var(--runa)" />
      <span className="t-dato suave">Scavengers, juego de rol</span>
      <i />
    </footer>
  )
}
