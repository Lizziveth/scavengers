import { createBrowserRouter } from 'react-router'
import MarcoDeHoja from './hoja/MarcoDeHoja.tsx'
import { Marco } from './marco/Marco.tsx'
import { MarcoDeMecanicas } from './mecanicas/MarcoDeMecanicas.tsx'
import AlgoFallo from './paginas/AlgoFallo.tsx'
import Basico from './paginas/Basico.tsx'
import Buscar from './paginas/Buscar.tsx'
import Calculadora from './paginas/Calculadora.tsx'
import Habilidades from './paginas/Habilidades.tsx'
import Inventario from './paginas/Inventario.tsx'
import Inicio from './paginas/Inicio.tsx'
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
import PanelFormulas from './paginas/PanelFormulas.tsx'
import Personajes from './paginas/Personajes.tsx'
export const rutas = createBrowserRouter([
  {
    element: <Marco />,
    errorElement: <AlgoFallo />,
    children: [
      { index: true, element: <Inicio /> },
      { path: 'personajes', element: <Personajes /> },
      {
        path: 'personajes/:slug',
        element: <MarcoDeHoja />,
        children: [
          { index: true, element: <Basico /> },
          { path: 'inventario', element: <Inventario /> },
          { path: 'habilidades', element: <Habilidades /> },
          { path: 'calculadora', element: <Calculadora /> },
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
      { path: 'panel/formulas', element: <PanelFormulas /> },

      { path: 'showcase', element: <Showcase /> },
      { path: '*', element: <NoExiste /> },
    ],
  },
])
