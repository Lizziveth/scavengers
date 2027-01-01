const LARGA = new Intl.DateTimeFormat('es', { dateStyle: 'long' })
const DIA = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'short' })
/** Los suecos escriben las fechas igual que la base de datos: 2026-03-12 */
export const hoy = () => new Date().toLocaleDateString('sv')
const CORTA = new Intl.DateTimeFormat('es', {
  day: 'numeric',
  month: 'short',
  year: 'numeric',
})
/** 2026-03-12 → 12 de marzo de 2026. A mediodía, para que no cambie de día */
export const fechaLarga = (dia: string | null) =>
  dia ? LARGA.format(new Date(`${dia}T12:00`)) : '[fecha]'
/** La de la Crónica: 13 de diciembre, 2026 */
export const fechaEnTitulo = (dia: string | null) =>
  fechaLarga(dia).replace(/ de (\d{4})$/, ', $1')
/** La que se lee en grande: 12 mar */
export const diaYMes = (dia: string | null) =>
  dia ? DIA.format(new Date(`${dia}T12:00`)) : '[fecha]'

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
