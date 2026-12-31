import { useState, type ReactNode } from 'react'
import { Boton } from './Boton.tsx'
import { Columna, Fila } from './Caja.tsx'
import { Confirmar } from './Confirmar.tsx'
import { Interruptor } from './Interruptor.tsx'
import { Panel } from './Panel.tsx'
type Props = {
  titulo: string
  /** Qué se pierde al borrar. Sin esto no hay botón */
  borra?: { que: string; texto: string; hazlo: () => Promise<unknown> }
  oculta?: { valor: boolean; cambia: (oculta: boolean) => void }
  guarda: (campos: FormData) => Promise<void>
  cierra: () => void
  children: ReactNode
}
/** El panel de editar algo de la wiki: sus campos, si se ve, guardar y borrar */
export function VentanaDeWiki(p: Props) {
  const [borrando, setBorrando] = useState(false)
  const [guardando, setGuardando] = useState(false)
  async function guarda(campos: FormData) {
    setGuardando(true)
    await p.guarda(campos)
    setGuardando(false)
  }
  if (borrando && p.borra) {
    return (
      <Confirmar
        titulo={`Borrar ${p.borra.que}`}
        texto={p.borra.texto}
        boton="Borrar"
        confirma={p.borra.hazlo}
        cierra={() => setBorrando(false)}
      />
    )
  }
  return (
    <Panel
      titulo={p.titulo}
      cierra={p.cierra}
      ancho={560}
      pie={
        <>
          <Boton
            type="submit"
            form="de-la-wiki"
            tipo="primario"
            cargando={guardando && 'Guardando…'}
          >
            Guardar
          </Boton>
          <Boton onClick={p.cierra}>Cancelar</Boton>
          {p.borra && (
            <Boton style={{ marginLeft: 'auto' }} onClick={() => setBorrando(true)}>
              Borrar
            </Boton>
          )}
        </>
      }
    >
      <form id="de-la-wiki" action={guarda}>
        <Columna g={16}>
          {p.children}
          {p.oculta && (
            <Fila g={16}>
              <Interruptor
                nombre="Solo la ve el GM"
                encendido={p.oculta.valor}
                cambia={p.oculta.cambia}
              />
              Solo la ve el GM
            </Fila>
          )}
        </Columna>
      </form>
    </Panel>
  )
}
