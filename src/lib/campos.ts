/** Lee los campos de un formulario por su nombre, sin espacios de más */
export function leeDe(campos: FormData) {
  const texto = (campo: string) => String(campos.get(campo) ?? '').trim()
  return {
    texto,
    /** Vacío se guarda como nada */
    oNada: (campo: string) => texto(campo) || null,
    numero: (campo: string) => Number(texto(campo)) || 0,
  }
}
