import type { ComponentProps } from 'react'
import { Link } from 'react-router'
import './Boton.css'
import { clasesDeBoton, type Aspecto } from '../lib/clasesDeBoton.ts'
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
export function Vuelta({ a, children }: { a: string; children: string }) {
  return (
    <Link to={a} className="vuelta">
      <Icono nombre="volver" color="var(--runa)" />
      <span>{children}</span>
    </Link>
  )
}
type PropsBoton = ComponentProps<typeof Link> & Aspecto
/** enlace tipo boton*/
export function EnlaceBoton({ tipo, bajo, ancho, ...p }: PropsBoton) {
  return <Link {...p} className={clasesDeBoton({ tipo, bajo, ancho })} />
}
