// Pone el tema antes de dibujar nada, para que no se vea el cambio de color
try {
  document.documentElement.dataset.tema = localStorage.getItem('tema') || 'morado'
} catch {
  // El navegador no deja guardar nada: se queda el morado
}
