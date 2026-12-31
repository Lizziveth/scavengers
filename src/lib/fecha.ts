const LARGA = new Intl.DateTimeFormat('es', { dateStyle: 'long' })
const DIA = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'short' })
const CORTA = new Intl.DateTimeFormat('es', {
  day: 'numeric',
  month: 'short',
  year: 'numeric',
})
/** 2026-03-12 → 12 de marzo de 2026. A mediodía, para que no cambie de día */
export const fechaLarga = (dia: string | null) =>
  dia ? LARGA.format(new Date(`${dia}T12:00`)) : '[fecha]'
/** La de las listas: 12 mar 2026 */
export const fechaCorta = (dia: string | null) =>
  dia ? CORTA.format(new Date(`${dia}T12:00`)) : '[fecha]'
/** Hace un momento, hace 5 minutos, hace 3 horas, ayer… y después, el día */
export function haceCuanto(cuando: string, ahora = Date.now()) {
  const minutos = Math.round((ahora - Date.parse(cuando)) / 60000)
  if (minutos < 2) return 'hace un momento'
  if (minutos < 60) return `hace ${minutos} minutos`
  const horas = Math.round(minutos / 60)
  if (horas < 24) return `hace ${horas} ${horas === 1 ? 'hora' : 'horas'}`
  const dias = Math.round(horas / 24)
  if (dias < 8) return dias === 1 ? 'ayer' : `hace ${dias} días`
  return DIA.format(new Date(cuando))
}
