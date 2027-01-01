import type { ComponentType } from 'react'
import { createBrowserRouter } from 'react-router'
import { MarcoDeHistoria } from './historia/MarcoDeHistoria.tsx'
import { Marco } from './marco/Marco.tsx'
import { MarcoDeMecanicas } from './mecanicas/MarcoDeMecanicas.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import { Descargando } from './paginas/Descargando.tsx'
import Inicio from './paginas/Inicio.tsx'
import NoExiste from './paginas/NoExiste.tsx'
import { MarcoDePanel } from './panel/MarcoDePanel.tsx'
type Archivo = Promise<{ default: ComponentType }>
/** Descarga el archivo de una página la primera vez que se abre */
const de = (abre: () => Archivo) => ({
  lazy: async () => ({ Component: (await abre()).default }),
})
const hoja = [
  { index: true, ...de(() => import('./paginas/Basico.tsx')) },
  { path: 'inventario', ...de(() => import('./paginas/Inventario.tsx')) },
  { path: 'habilidades', ...de(() => import('./paginas/Habilidades.tsx')) },
  { path: 'calculadora', ...de(() => import('./paginas/Calculadora.tsx')) },
  { path: 'historia', ...de(() => import('./paginas/HistoriaDeHoja.tsx')) },
  { path: 'social', ...de(() => import('./paginas/Social.tsx')) },
  { path: 'notas', ...de(() => import('./paginas/Notas.tsx')) },
]
const historia = [
  { index: true, ...de(() => import('./paginas/historia/Resumen.tsx')) },
  { path: 'tiempo', ...de(() => import('./paginas/historia/Tiempo.tsx')) },
  { path: 'sesiones', ...de(() => import('./paginas/historia/Sesiones.tsx')) },
  { path: 'sesiones/:numero', ...de(() => import('./paginas/historia/Sesion.tsx')) },
  { path: 'mundo', ...de(() => import('./paginas/historia/Mundo.tsx')) },
  { path: 'mundo/:slug', ...de(() => import('./paginas/historia/DelMundo.tsx')) },
]
const mecanicas = [
  { path: 'reglas', ...de(() => import('./paginas/mecanicas/Reglas.tsx')) },
  { path: 'clases', ...de(() => import('./paginas/mecanicas/Clases.tsx')) },
  { path: 'clases/:slug', ...de(() => import('./paginas/mecanicas/Clase.tsx')) },
  { path: 'razas', ...de(() => import('./paginas/mecanicas/Razas.tsx')) },
  { path: 'razas/:slug', ...de(() => import('./paginas/mecanicas/Raza.tsx')) },
  { path: 'elementos', ...de(() => import('./paginas/mecanicas/Elementos.tsx')) },
  { path: 'estados', ...de(() => import('./paginas/mecanicas/Estados.tsx')) },
  { path: 'estados/:slug', ...de(() => import('./paginas/mecanicas/Estado.tsx')) },
  {
    path: 'habilidades',
    ...de(() => import('./paginas/mecanicas/HabilidadesDeWiki.tsx')),
  },
  { path: 'fits', ...de(() => import('./paginas/mecanicas/FitsDeWiki.tsx')) },
  { path: 'objetos', ...de(() => import('./paginas/mecanicas/Objetos.tsx')) },
  {
    path: 'objetos/:slug',
    ...de(() => import('./paginas/mecanicas/ObjetoDeWiki.tsx')),
  },
  { path: 'glosario', ...de(() => import('./paginas/mecanicas/Glosario.tsx')) },
]
const panel = [
  { index: true, ...de(() => import('./paginas/panel/PanelCronica.tsx')) },
  { path: 'personajes', ...de(() => import('./paginas/panel/PanelPersonajes.tsx')) },
  { path: 'mecanicas', ...de(() => import('./paginas/panel/PanelMecanicas.tsx')) },
  { path: 'formulas', ...de(() => import('./paginas/PanelFormulas.tsx')) },
]
const paginas = [
  { index: true, element: <Inicio /> },
  { path: 'cronica/:id', ...de(() => import('./paginas/EntradaDeCronica.tsx')) },
  { path: 'personajes', ...de(() => import('./paginas/Personajes.tsx')) },
  {
    path: 'personajes/:slug',
    ...de(() => import('./hoja/MarcoDeHoja.tsx')),
    children: hoja,
  },
  { path: 'historia', element: <MarcoDeHistoria />, children: historia },
  { path: 'buscar', ...de(() => import('./paginas/Buscar.tsx')) },
  { path: 'mecanicas', ...de(() => import('./paginas/mecanicas/Indice.tsx')) },
  { path: 'mecanicas', element: <MarcoDeMecanicas />, children: mecanicas },
  { path: 'panel', element: <MarcoDePanel />, children: panel },
  { path: 'showcase', ...de(() => import('./paginas/Showcase.tsx')) },
  { path: '*', element: <NoExiste /> },
]
export const rutas = createBrowserRouter([
  {
    element: <Marco />,
    errorElement: <AlgoFallo />,
    // El menú y el pie se ven desde el principio, aunque la página tarde
    children: [{ HydrateFallback: Descargando, children: paginas }],
  },
])
