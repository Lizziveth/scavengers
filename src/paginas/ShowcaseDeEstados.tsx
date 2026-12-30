import { useState } from 'react'
import { useAvisar } from '../lib/avisos.ts'
import { Pestanas } from '../marco/Pestanas.tsx'
import { Boton } from '../piezas/Boton.tsx'
import { Columna, Fila } from '../piezas/Caja.tsx'
import { Confirmar } from '../piezas/Confirmar.tsx'
import { Cargando, NoCarga, Vacio } from '../piezas/EstadoDeLista.tsx'
const PESTANAS = [
  ['/showcase', 'Básico'],
  ['/showcase/inventario', 'Inventario'],
  ['/showcase/habilidades', 'Habilidades'],
] as const
const BORRADO =
  'Se borrará “Casco del guardián floral” con sus bonos y cartas. ' +
  'No afecta a otros personajes.'
export function ShowcaseDeEstados() {
  const avisar = useAvisar()
  const [borrar, setBorrar] = useState(false)
  const bien = () => avisar({ tipo: 'bien', texto: 'Se ha guardado la hoja' })
  const mal = () =>
    avisar({
      tipo: 'mal',
      texto: 'No se ha guardado la hoja',
      accion: 'Reintentar',
      alPulsar: bien,
    })
  return (
    <Columna g={40}>
      <Pestanas nombre="Ejemplo" pestanas={PESTANAS} />
      <Columna g={40} className="margen">
        <Fila g={16}>
          <Boton onClick={bien}>Aviso bueno</Boton>
          <Boton onClick={mal}>Aviso malo</Boton>
          <Boton onClick={() => setBorrar(true)}>Borrar algo</Boton>
        </Fila>
        <Cargando />
        <NoCarga que="los estados" reintenta={bien} />
        <Vacio>Todavía no hay nada.</Vacio>
      </Columna>
      {borrar && (
        <Confirmar
          titulo="Borrar objeto"
          texto={BORRADO}
          boton="Borrar casco"
          confirma={bien}
          cierra={() => setBorrar(false)}
        />
      )}
    </Columna>
  )
}
