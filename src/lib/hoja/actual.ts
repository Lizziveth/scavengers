import { useOutletContext } from 'react-router'
import type { Hoja } from './tipos.ts'
/** La hoja que se está viendo, desde cualquiera de sus pestañas */
export const useHojaActual = () => useOutletContext<Hoja>()
