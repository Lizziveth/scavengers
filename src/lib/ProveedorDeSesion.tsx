import type { ReactNode } from 'react'
import { ContextoDeSesion } from './quien.ts'
import { useSesion } from './sesion.ts'
export function ProveedorDeSesion({ children }: { children: ReactNode }) {
  return <ContextoDeSesion value={useSesion()}>{children}</ContextoDeSesion>
}
