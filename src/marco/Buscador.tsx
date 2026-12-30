import { useNavigate } from 'react-router'
import { Icono } from '../piezas/Icono.tsx'
export function Buscador() {
  const ir = useNavigate()
  function buscar(datos: FormData) {
    const q = String(datos.get('q')).trim()
    if (q) ir(`/buscar?q=${encodeURIComponent(q)}`)
  }
  return (
    <search>
      <form action={buscar} className="buscador">
        <Icono nombre="lupa" />
        <input
          type="search"
          name="q"
          aria-label="Buscar en la wiki"
          placeholder="Buscar en la wiki"
          autoComplete="off"
        />
      </form>
    </search>
  )
}
