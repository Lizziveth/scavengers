import { createBrowserRouter } from 'react-router'
import MarcoDeHoja from './hoja/MarcoDeHoja.tsx'
import { MarcoDeHistoria } from './historia/MarcoDeHistoria.tsx'
import { Marco } from './marco/Marco.tsx'
import { MarcoDeMecanicas } from './mecanicas/MarcoDeMecanicas.tsx'
import { MarcoDePanel } from './panel/MarcoDePanel.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import Basico from './paginas/Basico.tsx'
import Buscar from './paginas/Buscar.tsx'
import Calculadora from './paginas/Calculadora.tsx'
import EntradaDeCronica from './paginas/EntradaDeCronica.tsx'
import Habilidades from './paginas/Habilidades.tsx'
import HistoriaDeHoja from './paginas/HistoriaDeHoja.tsx'
import Inventario from './paginas/Inventario.tsx'
import Inicio from './paginas/Inicio.tsx'
import DelMundo from './paginas/historia/DelMundo.tsx'
import Mundo from './paginas/historia/Mundo.tsx'
import Resumen from './paginas/historia/Resumen.tsx'
import Sesion from './paginas/historia/Sesion.tsx'
import Sesiones from './paginas/historia/Sesiones.tsx'
import Clase from './paginas/mecanicas/Clase.tsx'
import Clases from './paginas/mecanicas/Clases.tsx'
import Estado from './paginas/mecanicas/Estado.tsx'
import Estados from './paginas/mecanicas/Estados.tsx'
import FitsDeWiki from './paginas/mecanicas/FitsDeWiki.tsx'
import Glosario from './paginas/mecanicas/Glosario.tsx'
import HabilidadesDeWiki from './paginas/mecanicas/HabilidadesDeWiki.tsx'
import Indice from './paginas/mecanicas/Indice.tsx'
import ObjetoDeWiki from './paginas/mecanicas/ObjetoDeWiki.tsx'
import Objetos from './paginas/mecanicas/Objetos.tsx'
import Raza from './paginas/mecanicas/Raza.tsx'
import Razas from './paginas/mecanicas/Razas.tsx'
import Reglas from './paginas/mecanicas/Reglas.tsx'
import Showcase from './paginas/Showcase.tsx'
import NoExiste from './paginas/NoExiste.tsx'
import Notas from './paginas/Notas.tsx'
import PanelCronica from './paginas/panel/PanelCronica.tsx'
import PanelMecanicas from './paginas/panel/PanelMecanicas.tsx'
import PanelPersonajes from './paginas/panel/PanelPersonajes.tsx'
import PanelFormulas from './paginas/PanelFormulas.tsx'
import Personajes from './paginas/Personajes.tsx'
import Social from './paginas/Social.tsx'
export const rutas = createBrowserRouter([
  {
    element: <Marco />,
    errorElement: <AlgoFallo />,
    children: [
      { index: true, element: <Inicio /> },
      { path: 'cronica/:version', element: <EntradaDeCronica /> },
      { path: 'personajes', element: <Personajes /> },
      {
        path: 'personajes/:slug',
        element: <MarcoDeHoja />,
        children: [
          { index: true, element: <Basico /> },
          { path: 'inventario', element: <Inventario /> },
          { path: 'habilidades', element: <Habilidades /> },
          { path: 'calculadora', element: <Calculadora /> },
          { path: 'historia', element: <HistoriaDeHoja /> },
          { path: 'social', element: <Social /> },
          { path: 'notas', element: <Notas /> },
        ],
      },
      {
        path: 'historia',
        element: <MarcoDeHistoria />,
        children: [
          { index: true, element: <Resumen /> },
          { path: 'sesiones', element: <Sesiones /> },
          { path: 'sesiones/:numero', element: <Sesion /> },
          { path: 'mundo', element: <Mundo /> },
          { path: 'mundo/:slug', element: <DelMundo /> },
        ],
      },
      { path: 'buscar', element: <Buscar /> },
      { path: 'mecanicas', element: <Indice /> },
      {
        path: 'mecanicas',
        element: <MarcoDeMecanicas />,
        children: [
          { path: 'reglas', element: <Reglas /> },
          { path: 'reglas', element: <Reglas /> },
          { path: 'clases', element: <Clases /> },
          { path: 'clases/:slug', element: <Clase /> },
          { path: 'razas', element: <Razas /> },
          { path: 'razas/:slug', element: <Raza /> },
          { path: 'estados', element: <Estados /> },
          { path: 'estados', element: <Estados /> },
          { path: 'estados/:slug', element: <Estado /> },
          { path: 'habilidades', element: <HabilidadesDeWiki /> },
          { path: 'fits', element: <FitsDeWiki /> },
          { path: 'objetos', element: <Objetos /> },
          { path: 'objetos/:slug', element: <ObjetoDeWiki /> },
          { path: 'glosario', element: <Glosario /> },
        ],
      },
      {
        path: 'panel',
        element: <MarcoDePanel />,
        children: [
          { index: true, element: <PanelCronica /> },
          { path: 'personajes', element: <PanelPersonajes /> },
          { path: 'mecanicas', element: <PanelMecanicas /> },
          { path: 'formulas', element: <PanelFormulas /> },
        ],
      },
      { path: 'showcase', element: <Showcase /> },
      { path: '*', element: <NoExiste /> },
    ],
  },
])
