import { useEffect, useState } from 'react'
import { useSearchParams } from 'react-router'
/** Un filtro guardado en la dirección: ?tipo=buff. Vacío, se quita */
export function useNota(nombre: string) {
  const [notas, setNotas] = useSearchParams()
  const pon = (valor: string) =>
    setNotas(
      (antes) => {
        if (valor) antes.set(nombre, valor)
        else antes.delete(nombre)
        return antes
      },
      { replace: true, preventScrollReset: true },
    )
  return [notas.get(nombre) ?? '', pon] as const
}
/** Lo que se escribe en un buscador. Pasa a la dirección al parar de escribir */
export function useBuscado() {
  const [q, ponQ] = useNota('q')
  const [texto, setTexto] = useState(q)
  const [antes, setAntes] = useState(q)
  const [mio, setMio] = useState(q)
  // Si la dirección cambia desde fuera, con un enlace, manda ella
  if (q !== antes) {
    setAntes(q)
    if (q !== mio) setTexto(q)
  }
  useEffect(() => {
    if (texto === q) return
    const reloj = setTimeout(() => {
      setMio(texto)
      ponQ(texto)
    }, 400)
    return () => clearTimeout(reloj)
  })
  return [texto, setTexto] as const
}

/** Enseña una lista de poco en poco. Si cambia el filtro, vuelve a empezar */
export function useDePocoEnPoco<T>(lista: T[], cuantas: number, filtro = '') {
  const [visto, setVisto] = useState({ filtro, hasta: cuantas })
  const hasta = visto.filtro === filtro ? visto.hasta : cuantas
  return {
    vistas: lista.slice(0, hasta),
    faltan: Math.max(0, lista.length - hasta),
    mas: () => setVisto({ filtro, hasta: hasta + cuantas }),
  }
}
