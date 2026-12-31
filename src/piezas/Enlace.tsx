import type { ComponentProps } from 'react'
import { Link, useLocation } from 'react-router'
import './Boton.css'
import { clasesDeBoton, type Aspecto } from '../lib/clasesDeBoton.ts'
import { useQuien } from '../lib/quien.ts'
import { Icono } from './Icono.tsx'
import './Enlace.css'
/**el texto que es rosa es interactuable en esta pagina*/
export function Accion({ className = '', ...p }: ComponentProps<'button'>) {
  return <button type="button" {...p} className={`accion ${className}`} />
}
/**el mismo texto lleva a otra pagina*/
export function EnlaceRosa(p: ComponentProps<typeof Link>) {
  return <Link {...p} className="accion" />
}
/**flechas llevan a pagina de antes*/
type PropsVuelta = {
  a: string
  /** Lo que se edita en el panel: origenes-12. Solo lo ve el GM */
  edita?: string
  children: string
}
/** La flecha y el nombre de la página de antes */
export function Vuelta({ a, edita, children }: PropsVuelta) {
  const { esGM } = useQuien()
  const { pathname } = useLocation()
  const vuelta = (
    <Link to={a} className="vuelta">
      <Icono nombre="volver" color="var(--runa)" />
      <span>{children}</span>
    </Link>
  )
  if (!edita || !esGM) return vuelta
  return (
    <span className="vuelta-y-editar">
      {vuelta}
      <EnlaceRosa to={`/panel/mecanicas?editar=${edita}`} state={{ desde: pathname }}>
        Editar
      </EnlaceRosa>
    </span>
  )
}
type PropsBoton = ComponentProps<typeof Link> & Aspecto
/** enlace tipo boton*/
export function EnlaceBoton({ tipo, bajo, ancho, ...p }: PropsBoton) {
  return <Link {...p} className={clasesDeBoton({ tipo, bajo, ancho })} />
}
